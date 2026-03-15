create table if not exists health_check (
    id bigint primary key,
    message varchar(255) not null
);

insert into health_check (id, message)
values (1, 'hello')
on conflict (id) do nothing;