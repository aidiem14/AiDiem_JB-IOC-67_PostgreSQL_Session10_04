create table products (
    id serial primary key,
    name varchar(100),
    stock int not null
);

create table orders (
    id serial primary key,
    product_id int references products(id),
    quantity int not null
);

insert into products (name, stock) values
('Laptop', 50),
('Mouse', 100),
('Keyboard', 80);

-- Tạo function
create or replace function update_product_stock()
returns trigger
language plpgsql
as $$
begin
    -- Khi thêm đơn hàng mới
    if tg_op = 'INSERT' then 
	update products set stock = stock - new.quantity
	where id = new.product_id;
    -- Khi sửa đơn hàng
    elsif tg_op = 'UPDATE' then
	update products set stock = stock + old.quantity - new.quantity
	where id = new.product_id;
    -- Khi xóa đơn hàng
    elsif tg_op = 'DELETE' then       
	update products set stock = stock + old.quantity
	where id = old.product_id;
    end if;
    return null;
end;
$$;

-- Tạo trigger
create trigger trg_update_stock
after insert or update or delete on orders
for each row
execute function update_product_stock();

-- Thực hành
-- Thêm đơn hàng
insert into orders (product_id, quantity) values (1, 5);
--Cập nhật đơn hàng
update orders set quantity = 8
where id = 1;
-- Xóa đơn hàng
delete from orders
where id = 1;

select * from products;
