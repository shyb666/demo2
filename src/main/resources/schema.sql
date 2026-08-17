create table if not exists sys_user (
    id bigserial primary key,
    username varchar(50) not null unique,
    nickname varchar(50) not null,
    password_hash varchar(100) not null,
    phone varchar(20) not null,
    gender varchar(16) not null default 'UNKNOWN',
    status smallint not null default 1,
    remark varchar(255),
    created_by varchar(50),
    updated_by varchar(50),
    created_at timestamp without time zone not null default current_timestamp,
    updated_at timestamp without time zone not null default current_timestamp
);

create index if not exists idx_sys_user_username on sys_user(username);
create index if not exists idx_sys_user_phone on sys_user(phone);
