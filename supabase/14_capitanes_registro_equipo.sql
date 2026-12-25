-- Registro de equipos por sus dos capitanes y duelo al inicio de cada pregunta.
begin;

create or replace function public.register_team(
  g uuid,
  p_team_idx integer,
  p_team_name text,
  p_captain_name text,
  p_members text[]
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  gm public.games;
  captain_player public.players;
  clean_team text;
  clean_captain text;
  member_name text;
  member_order integer := 1;
begin
  select * into gm from public.games where id = g for update;
  if not found or gm.status <> 'lobby' then
    raise exception 'El registro de equipos ya está cerrado';
  end if;
  if auth.uid() is null then raise exception 'Inicia la sesión del teléfono'; end if;
  if p_team_idx is null or p_team_idx not in (1,2) then raise exception 'Selecciona uno de los dos equipos'; end if;

  clean_team := left(trim(coalesce(p_team_name,'')),40);
  clean_captain := left(trim(coalesce(p_captain_name,'')),30);
  if clean_team = '' or clean_captain = '' then
    raise exception 'Escribe el nombre del equipo y del capitán';
  end if;
  if coalesce(array_length(p_members,1),0) < 1 then
    raise exception 'Agrega al menos un integrante además del capitán';
  end if;
  if coalesce(array_length(p_members,1),0) > 29 then
    raise exception 'El equipo puede tener hasta 30 personas contando al capitán';
  end if;

  if exists (
    select 1 from public.captains c
    where c.game_id=g and c.round_no=0 and c.team_idx=p_team_idx
  ) then
    raise exception 'Ese equipo ya tiene capitán. El otro teléfono debe registrar el equipo contrario';
  end if;
  if exists (select 1 from public.players p where p.game_id=g and p.user_id=auth.uid()) then
    raise exception 'Este teléfono ya registró un equipo';
  end if;

  update public.teams set name=clean_team where game_id=g and idx=p_team_idx;
  insert into public.players(game_id,user_id,name,team_idx,turn_order,connected)
  values(g,auth.uid(),clean_captain,p_team_idx,0,true)
  returning * into captain_player;

  for member_name in
    select left(trim(u.name),30)
    from unnest(coalesce(p_members,'{}'::text[])) as u(name)
    where trim(coalesce(u.name,'')) <> ''
  loop
    if lower(member_name) <> lower(clean_captain) then
      insert into public.players(game_id,user_id,name,team_idx,turn_order,connected)
      values(g,gen_random_uuid(),member_name,p_team_idx,member_order,false);
      member_order := member_order + 1;
    end if;
  end loop;

  if member_order = 1 then
    raise exception 'Agrega al menos un integrante con un nombre distinto al capitán';
  end if;

  insert into public.captains(game_id,round_no,team_idx,player_id,vote_count,tie_broken)
  values(g,0,p_team_idx,captain_player.id,0,false);
end;
$$;

create or replace function public.start_game(g uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  captain_total integer;
  team_one integer;
  team_two integer;
begin
  if not public.is_admin(g) then raise exception 'No autorizado'; end if;
  perform 1 from public.games where id=g and status='lobby' for update;
  if not found then raise exception 'La sala ya inició o no existe'; end if;

  select count(*) into captain_total
  from public.captains where game_id=g and round_no=0 and team_idx in (1,2);
  if captain_total <> 2 then
    raise exception 'Falta que un capitán registre uno de los equipos';
  end if;

  select count(*) into team_one from public.players where game_id=g and team_idx=1;
  select count(*) into team_two from public.players where game_id=g and team_idx=2;
  if team_one < 2 or team_two < 2 then
    raise exception 'Cada equipo necesita un capitán y al menos un integrante adicional';
  end if;

  update public.games
  set status='playing', phase='lobby', round_no=0, round_points=0,
      strikes=0, active_team=null, current_player=null, duel_open=false,
      turn_index=0, turn_started_at=null, tv_screen='waiting'
  where id=g;
end;
$$;

create or replace function public.prepare_round(g uuid, q uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  gm public.games;
  question_row public.questions;
  answer_total integer;
  next_round integer;
  captain_total integer;
begin
  if not public.is_admin(g) then raise exception 'No autorizado'; end if;
  select * into gm from public.games where id=g for update;
  if not found or gm.status <> 'playing' then raise exception 'La partida no está activa'; end if;
  if gm.phase not in ('lobby','round_end') then
    raise exception 'La ronda actual todavía no termina';
  end if;

  next_round := gm.round_no + 1;
  if next_round > gm.round_limit then raise exception 'Ya se alcanzó el límite de rondas'; end if;

  select * into question_row from public.questions
  where id=q and owner=auth.uid() and active=true;
  if not found then raise exception 'Pregunta inválida o inactiva'; end if;

  select count(*) into answer_total from public.answers where question_id=q;
  if answer_total < 1 then raise exception 'La pregunta no tiene respuestas'; end if;

  select count(*) into captain_total
  from public.captains where game_id=g and round_no=0 and team_idx in (1,2);
  if captain_total <> 2 then raise exception 'Faltan capitanes registrados'; end if;

  delete from public.captain_votes where game_id=g and round_no=next_round;
  delete from public.captains where game_id=g and round_no=next_round;
  insert into public.captains(game_id,round_no,team_idx,player_id,vote_count,tie_broken)
  select game_id,next_round,team_idx,player_id,0,false
  from public.captains
  where game_id=g and round_no=0;

  update public.games
  set round_no=next_round, question_id=q, question_text=question_row.text,
      slot_count=answer_total, phase='duel', duel_open=true,
      strikes=0, round_points=0, active_team=null, current_player=null,
      turn_index=0, turn_started_at=null, status='playing', tv_screen='game'
  where id=g;
end;
$$;

create or replace function public.buzz(g uuid)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  gm public.games;
  me public.players;
  first_player uuid;
  inserted_count integer;
begin
  select * into gm from public.games where id=g for update;
  if not found or gm.status <> 'playing' or gm.phase <> 'duel' or not gm.duel_open then
    return false;
  end if;

  select * into me from public.players where game_id=g and user_id=auth.uid();
  if not found or me.team_idx not in (1,2) then return false; end if;

  if not exists (
    select 1 from public.captains c
    where c.game_id=g and c.round_no=gm.round_no
      and c.team_idx=me.team_idx and c.player_id=me.id
  ) then return false; end if;

  insert into public.buzzes(game_id,round_no,player_id)
  values(g,gm.round_no,me.id)
  on conflict do nothing;
  get diagnostics inserted_count = row_count;

  if inserted_count=1 then
    select id into first_player
    from public.players
    where game_id=g and team_idx=me.team_idx
    order by turn_order, id
    limit 1;

    if first_player is null then return false; end if;

    update public.games
    set duel_open=false, phase='play', active_team=me.team_idx,
        turn_index=0, strikes=0, current_player=first_player,
        turn_started_at=clock_timestamp()
    where id=g;
    return true;
  end if;
  return false;
end;
$$;

create or replace function public.set_tv_screen(g uuid, s text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare gm public.games;
begin
  if not public.is_admin(g) then raise exception 'No autorizado'; end if;
  if s not in ('waiting','rules','game') then raise exception 'Pantalla inválida'; end if;
  select * into gm from public.games where id=g;
  if not found then raise exception 'Partida inexistente'; end if;
  if s in ('waiting','rules') and gm.status<>'lobby' then
    raise exception 'Esta pantalla solo está disponible antes de iniciar';
  end if;
  update public.games set tv_screen=s where id=g;
end;
$$;

revoke all on function public.join_game(text,text) from public, anon, authenticated;
revoke all on function public.register_team(uuid,integer,text,text,text[]) from public, anon;
revoke all on function public.start_game(uuid) from public, anon;
revoke all on function public.prepare_round(uuid,uuid) from public, anon;
revoke all on function public.buzz(uuid) from public, anon;
revoke all on function public.set_tv_screen(uuid,text) from public, anon;

grant execute on function public.register_team(uuid,integer,text,text,text[]) to authenticated;
grant execute on function public.start_game(uuid) to authenticated;
grant execute on function public.prepare_round(uuid,uuid) to authenticated;
grant execute on function public.buzz(uuid) to authenticated;
grant execute on function public.set_tv_screen(uuid,text) to authenticated;

commit;
