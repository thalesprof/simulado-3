create schema if not exists biblioteca;

create table if not exists biblioteca.books (
    book_id SERIAL primary key,
    title VARCHAR(150) not null,
    author VARCHAR(100) not null,
    genre VARCHAR(50) not null,
    published_year INT
);

comment on
table biblioteca.books is 'tabela que guarda os livros';

comment on
column biblioteca.books.book_id is 'id do livro.';

comment on
column biblioteca.books.title is 'titulo do livro.';

comment on
column biblioteca.books.author is 'autor do livro.';

comment on
column biblioteca.books.genre is 'genero no livro.';

comment on
column biblioteca.books.published_year is 'ano que o livro foi publicado.';

create table if not exists biblioteca.users (
    user_id SERIAL primary key,
    name VARCHAR(100) not null,
    email VARCHAR(150) unique not null
);

comment on
table biblioteca.users is 'tabela que guarda os usuarios.';

comment on
column biblioteca.users.user_id is 'id do usuario.';

comment on
column biblioteca.users.name is 'nome do usuario.';

comment on
column biblioteca.users.email is 'email do usuario.';

create table if not exists biblioteca.loans (
    loan_id SERIAL primary key,
    book_id INT not null,
    user_id INT not null,
    loan_date DATE not null,
    return_date DATE,
    constraint fk_book foreign key (book_id) references biblioteca.books(book_id),
    constraint fk_user foreign key (user_id) references biblioteca.users(user_id),
    constraint chk_dates check (return_date is null
	or return_date >= loan_date)
);

comment on
table biblioteca.loans is 'tabela que guarda os emprestimos dos livros.';

comment on
column biblioteca.loans.loan_id is 'id dos emprestimos.';

comment on
column biblioteca.loans.book_id is 'livro emprestado.';

comment on
column biblioteca.loans.user_id is 'usuario que fez o emprestimo.';

comment on
column biblioteca.loans.loan_date is 'data que foi feito o emprestimo.';

comment on
column biblioteca.loans.return_date is 'data de quando o livro foi devolvido.';

create or replace
procedure biblioteca.add_book(
    p_title VARCHAR,
    p_author VARCHAR,
    p_genre VARCHAR,
    p_published_year INT
)
language plpgsql
as $$
begin
    insert
	into
	biblioteca.books (title,
	author,
	genre,
	published_year)
values (p_title,
p_author,
p_genre,
p_published_year);
end;

$$;

create or replace
procedure biblioteca.update_book(
    p_book_id INT,
    p_title VARCHAR,
    p_author VARCHAR,
    p_genre VARCHAR,
    p_published_year INT
)
language plpgsql
as $$
begin
    update
	biblioteca.books
set
	title = p_title,
	author = p_author,
	genre = p_genre,
	published_year = p_published_year
where
	book_id = p_book_id;
end;

$$;

create or replace
procedure biblioteca.delete_book(p_book_id INT)
language plpgsql
as $$
begin
    delete
from
	biblioteca.books
where
	book_id = p_book_id;
end;

$$;

create or replace
function biblioteca.search_books(
    p_book_id INT default null,
    p_title VARCHAR default null,
    p_author VARCHAR default null,
    p_genre VARCHAR default null,
    p_published_year INT default null
)
returns table (
    book_id INT,
    title VARCHAR(150),
    author VARCHAR(100),
    genre VARCHAR(50),
    published_year INT
)
language plpgsql
as $$
begin
    return QUERY
    select
	b.book_id,
	b.title,
	b.author,
	b.genre,
	b.published_year
from
	biblioteca.books b
where
	(p_book_id is null
		or b.book_id = p_book_id)
	and (p_title is null
		or b.title = p_title)
	and (p_author is null
		or b.author = p_author)
	and (p_genre is null
		or b.genre = p_genre)
	and (p_published_year is null
		or b.published_year = p_published_year);
end;

$$;

create or replace
procedure biblioteca.add_user(
    p_name VARCHAR,
    p_email VARCHAR
)
language plpgsql
as $$
begin
    insert
	into
	biblioteca.users (name,
	email)
values (p_name,
p_email);
end;

$$;

create or replace
procedure biblioteca.update_user(
    p_user_id INT,
    p_name VARCHAR,
    p_email VARCHAR
)
language plpgsql
as $$
begin
    update
	biblioteca.users
set
	name = p_name,
	email = p_email
where
	user_id = p_user_id;
end;

$$;

create or replace
procedure biblioteca.delete_user(p_user_id INT)
language plpgsql
as $$
begin
    delete
from
	biblioteca.users
where
	user_id = p_user_id;
end;

$$;

create or replace
procedure biblioteca.register_loan(
    p_book_id INT,
    p_user_id INT,
    p_loan_date DATE
)
language plpgsql
as $$
begin
    if exists (
select
	1
from
	biblioteca.loans
where
	book_id = p_book_id
	and return_date is null
    ) then
        raise exception 'Livro já está emprestado.';
end if;

insert
	into
	biblioteca.loans (book_id,
	user_id,
	loan_date)
values (p_book_id,
p_user_id,
p_loan_date);
end;

$$;

create or replace
procedure biblioteca.register_return(
    p_loan_id INT,
    p_return_date DATE
)
language plpgsql
as $$
begin
    update
	biblioteca.loans
set
	return_date = p_return_date
where
	loan_id = p_loan_id;
end;

$$;

create or replace
function biblioteca.total_loans(p_user_id INT)
returns INT
language plpgsql
as $$
declare 
    total INT;

begin
    select
	COUNT(*)
into
	total
from
	biblioteca.loans
where
	user_id = p_user_id;

return total;
end;

$$;

create or replace
function biblioteca.search_users(
    p_user_id INT default null,
    p_name VARCHAR default null,
    p_email VARCHAR default null
)
returns table (
    user_id INT,
    name VARCHAR(100),
    email VARCHAR(150)
)
language plpgsql
as $$
begin
    return QUERY
    select
	u.user_id,
	u.name,
	u.email
from
	biblioteca.users u
where
	(p_user_id is null
		or u.user_id = p_user_id)
	and (p_name is null
		or u.name = p_name)
	and (p_email is null
		or u.email = p_email);
end;

$$;