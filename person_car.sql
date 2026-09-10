CREATE TABLE car (
    car_uid UUID NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    make VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    price NUMERIC(19, 2) NOT NULL CHECK (price > 0)
);

CREATE TABLE person (
    person_uid UUID NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender VARCHAR(7) NOT NULL,
    email VARCHAR(100),
    date_of_birth DATE NOT NULL,
    country_of_birth VARCHAR(50) NOT NULL,
    car_id UUID REFERENCES car(car_uid),
    UNIQUE(car_id),
    UNIQUE(email)
);

INSERT INTO car (make, model, price) 
VALUES 
    ('Land Rover', 'Sterling', 87665.38),
    ('GMC', 'Acadia', 17662.69);

INSERT INTO person (first_name, last_name, gender, email, date_of_birth, country_of_birth) 
VALUES 
    ('Fernanda', 'Beardon', 'Female', 'fernandab@is.gd', '1953-10-28', 'Comoros'),
    ('Omar', 'Colmore', 'Male', NULL, '1921-04-03', 'Finland'),
    ('Adriana', 'Matuschek', 'Female', 'amatuschek2@feedburner.com', '1965-02-28', 'Cameroon');