INSERT INTO app_user (
  name,
  last_name,
  date_of_birth,
  email,
  password_hash
)
VALUES
    ('Luis', 'SMorales', '1994-11-16', 'test.user01@example.com', 'placeholder-hash'),
    ('Anna', 'Schmidt', '1995-03-21', 'test.user02@example.com', 'placeholder-hash'),
    ('Pierre', 'Martin', '1992-07-12', 'test.user03@example.com', 'placeholder-hash'),
    ('Sofia', 'Hernandez', '1998-05-09', 'test.user04@example.com', 'placeholder-hash'),
    ('Thomas', 'Muller', '1989-12-03', 'test.user05@example.com', 'placeholder-hash'),
    ('Emma', 'Johnson', '1996-08-24', 'test.user06@example.com', 'placeholder-hash'),
    ('Carlos', 'Ramirez', '1991-02-15', 'test.user07@example.com', 'placeholder-hash'),
    ('Camille', 'Dubois', '1997-06-30', 'test.user08@example.com', 'placeholder-hash'),
    ('David', 'Wilson', '1987-10-18', 'test.user09@example.com', 'placeholder-hash'),
    ('Laura', 'Garcia', '1993-04-27', 'test.user10@example.com', 'placeholder-hash'),
    ('Lukas', 'Weber', '2000-01-11', 'test.user11@example.com', 'placeholder-hash'),
    ('Isabella', 'Rossi', '1995-09-05', 'test.user12@example.com', 'placeholder-hash'),
    ('Mateo', 'Fernandez', '1990-03-19', 'test.user13@example.com', 'placeholder-hash'),
    ('Charlotte', 'Bernard', '1999-11-22', 'test.user14@example.com', 'placeholder-hash'),
    ('Oliver', 'Brown', '1988-07-14', 'test.user15@example.com', 'placeholder-hash'),
    ('Valentina', 'Torres', '1996-12-08', 'test.user16@example.com', 'placeholder-hash'),
    ('Noah', 'Fischer', '1994-06-17', 'test.user17@example.com', 'placeholder-hash'),
    ('Elena', 'Petrova', '1992-02-28', 'test.user18@example.com', 'placeholder-hash'),
    ('Daniel', 'Lopez', '1997-08-10', 'test.user19@example.com', 'placeholder-hash'),
    ('Mia', 'Anderson', '2001-05-25', 'test.user20@example.com', 'placeholder-hash');

-- RETURNING app_user_id, name, last_name, email; -- Returns the immediately generated ID, and email, to validate insertion.
-- Commented to not flood the PowerShell console