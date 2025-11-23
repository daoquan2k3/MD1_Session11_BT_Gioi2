create table ss11_gioi2.accounts (
    account_id serial primary key ,
    customer_name varchar(100),
    balance numeric(12, 2)
);

create table ss11_gioi2.transactions (
    trans_id serial primary key ,
    account_id int references ss11_gioi2.accounts(account_id),
    amount numeric(12, 2),
    trans_type varchar(20),
    created_at timestamp default now()
);


create or replace procedure ss11_gioi2.transaction_log (
    a_id int,
    v_amount numeric(12,2)
) language plpgsql
as $$
declare
    v_balance numeric(12,2);
begin
    begin
        select balance into v_balance
        from ss11_gioi2.accounts
        where account_id = a_id;
        if v_balance < v_amount then
            raise exception 'Không đủ số dư';
        end if;

        update ss11_gioi2.accounts
        set balance = balance - v_amount
        where account_id = a_id;

        insert into ss11_gioi2.transactions (account_id, amount, trans_type, created_at)
        values (a_id, v_amount, 'withdraw', current_timestamp);
    exception
        when others then
            raise notice 'Giao dịch thất bại';
            Rollback;
            raise ;
    end;
end;
$$;

CALL ss11_gioi2.transaction_log(1, 500000.00);
