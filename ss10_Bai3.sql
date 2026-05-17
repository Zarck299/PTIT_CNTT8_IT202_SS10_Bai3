CREATE DATABASE IF NOT EXISTS rikkei_clinic_db;
USE rikkei_clinic_db;
/*
	-Phần phân tích: các bảng cần thiết để hoàn thành báo cáo: departments, patient và invoices
					các cột cần thiết: department_id, department_name ở departments, patient_id, department_id ở patients invoice_total,
patient_id ở invoices
	- Cấu trúc đề xuất: dùng JOIN để liên kết các bảng và GROUP BY để gom nhóm dữ liệu
    - Hàm tập hợp sử dụng: + COUNT() để tính số bệnh nhân
						   + SUM() để tính tổng chi phí
*/
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
);
CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    phone VARCHAR(15) NOT NULL,
    room_number VARCHAR(10),
    hiv_status VARCHAR(20),
    mental_health_history TEXT,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);
CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY,
    patient_id INT,
    amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);
CREATE TABLE pharmacy_inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    drug_name VARCHAR(255) NOT NULL,
    batch_number VARCHAR(50) NOT NULL,
    expiry_date DATE NOT NULL,
    quantity INT NOT NULL
);
CREATE TABLE medical_records (
    record_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100) NOT NULL,
    diagnosis TEXT NOT NULL, 
    total_cost DECIMAL(10,2) NOT NULL, 
    paid_amount DECIMAL(10,2) DEFAULT 0
);
CREATE TABLE vitals_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    heart_rate INT CHECK (heart_rate > 0),
    record_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);
INSERT INTO departments (department_id, department_name) VALUES 
(1, 'Khoa Noi'), 
(2, 'Khoa Ngoai');
INSERT INTO patients (patient_id, full_name, age, phone, room_number, hiv_status, mental_health_history, department_id) VALUES
(1, 'Nguyen Van A', 45, '0901234567', '101A', 'Negative', 'None', 1),
(2, 'Tran Thi B', 30, '0912345678', '102B', 'Positive', 'Depression 2020', 1),
(3, 'Le Hoang C', 50, '0923456789', '103A', 'Negative', 'Anxiety', 2);
INSERT INTO invoices (invoice_id, patient_id, amount) VALUES 
(101, 1, 500000), 
(102, 2, 300000), 
(103, 3, 1000000);
INSERT INTO pharmacy_inventory (drug_name, batch_number, expiry_date, quantity) VALUES
('Paracetamol', 'B001', '2026-12-31', 500),
('Amoxicillin', 'B002', '2025-10-15', 300),
('Ibuprofen', 'B003', '2027-01-20', 1000),
('Paracetamol', 'B004', '2025-08-01', 200);
INSERT INTO medical_records (patient_name, diagnosis, total_cost, paid_amount) VALUES 
('Nguyen Van A', 'Nhiem trung duong ruot', 1500000, 500000),
('Tran Thi B', 'Giai phau tham my', 50000000, 50000000),
('Le Hoang C', 'Viem da co dia', 2000000, 0);
INSERT INTO vitals_logs (patient_id, heart_rate, record_time) VALUES 
(1, 80, '2026-05-14 08:00:00'),
(1, 130, '2026-05-14 08:15:00');
INSERT INTO vitals_logs (patient_id, heart_rate, record_time) VALUES 
(2, 75, '2026-05-14 08:10:00');
CREATE VIEW department_revenue_view AS
SELECT 
    d.department_id,
    d.department_name,
    COUNT(DISTINCT p.patient_id) AS total_patients,
    SUM(i.invoice_total) AS total_revenue
FROM departments d
LEFT JOIN patients p
ON d.department_id = p.department_id
LEFT JOIN invoices i
ON p.patient_id = i.patient_id
GROUP BY 
    d.department_id,
    d.department_name;

SELECT *
FROM department_revenue_view;

UPDATE department_revenue_view
SET total_revenue = 999999999
WHERE department_id = 'D01';