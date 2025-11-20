-- Tạo function update_stock()
CREATE OR REPLACE FUNCTION update_stock()
RETURNS TRIGGER AS $$
BEGIN
    -- Khi có đơn hàng mới (INSERT)
    IF TG_OP = 'INSERT' THEN
        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

    -- Khi đơn hàng bị chỉnh sửa (UPDATE)
    ELSIF TG_OP = 'UPDATE' THEN
        -- Tính sự thay đổi số lượng
        DECLARE
            old_quantity INT := OLD.quantity;
            new_quantity INT := NEW.quantity;
        BEGIN
            UPDATE products
            SET stock = stock - (new_quantity - old_quantity)
            WHERE id = NEW.product_id;
        END;

    -- Khi đơn hàng bị xóa (DELETE)
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tạo trigger trg_update_stock
CREATE TRIGGER trg_update_stock
    AFTER INSERT OR UPDATE OR DELETE ON orders
    FOR EACH ROW
    EXECUTE FUNCTION update_stock();

-- Tạo bảng products
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    stock INT
);

-- Tạo bảng orders
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT
);

-- Chèn dữ liệu mẫu vào bảng products
INSERT INTO products (name, stock) VALUES
('Sách Java', 50),
('Áo thun', 30);

-- Thử insert đơn hàng
INSERT INTO orders (product_id, quantity) VALUES (1, 10); -- Tồn kho giảm 10

-- Thử update đơn hàng
UPDATE orders SET quantity = 15 WHERE id = 1; -- Tồn kho giảm thêm 5

-- Thử delete đơn hàng
DELETE FROM orders WHERE id = 1; -- Tồn kho tăng 15

-- Kiểm tra kết quả
SELECT * FROM products;
