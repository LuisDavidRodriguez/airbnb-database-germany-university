-- Mocked addresses since they are all diferent I do not want to generated them like phones using generat generate_series, I rather generated them with AI.
INSERT INTO address (
    street,
    neighborhood,
    number_ext,
    number_int,
    city,
    postal_code,
    state,
    country
)
VALUES
    -- User addresses (20)
    ('Calle Roble', 'Centro', '1001', NULL, 'Toluca', '50000', 'Estado de Mexico', 'Mexico'),
    ('Avenida Encino', 'Jardines', '1002', '2', 'Metepec', '52140', 'Estado de Mexico', 'Mexico'),
    ('Calle Fresno', 'Centro', '1003', NULL, 'Atlacomulco', '50450', 'Estado de Mexico', 'Mexico'),
    ('Calle Olivo', 'Del Valle', '1004', '4B', 'Ciudad de Mexico', '03100', 'Ciudad de Mexico', 'Mexico'),
    ('Calle Nogal', 'Americana', '1005', NULL, 'Guadalajara', '44160', 'Jalisco', 'Mexico'),
    ('Calle Sauce', 'Obispado', '1006', NULL, 'Monterrey', '64060', 'Nuevo Leon', 'Mexico'),
    ('Calle Lirio', 'Centro', '1007', NULL, 'Queretaro', '76000', 'Queretaro', 'Mexico'),
    ('Calle Cerezo', 'Centro', '1008', '3', 'Puebla', '72000', 'Puebla', 'Mexico'),
    ('Rue des Bleuets', 'Part-Dieu', '1009', NULL, 'Lyon', '69003', NULL, 'France'),
    ('Rue du Saule', 'Montmartre', '1010', '5', 'Paris', '75018', NULL, 'France'),
    ('Rue des Tilleuls', 'Krutenau', '1011', NULL, 'Strasbourg', '67000', NULL, 'France'),
    ('Rue des Etoiles', 'Centre', '1012', NULL, 'Bordeaux', '33000', NULL, 'France'),
    ('Beispielweg', 'Mitte', '1013', NULL, 'Berlin', '10115', 'Berlin', 'Germany'),
    ('Fichtenweg', 'Schwabing', '1014', NULL, 'Munich', '80802', 'Bavaria', 'Germany'),
    ('Lindenweg', 'Innenstadt', '1015', NULL, 'Frankfurt', '60311', 'Hesse', 'Germany'),
    ('Ahornweg', 'Altstadt', '1016', NULL, 'Cologne', '50667', 'North Rhine-Westphalia', 'Germany'),
    ('Maple Test Road', 'Downtown', '1017', NULL, 'Austin', '78701', 'Texas', 'United States'),
    ('Cedar Test Avenue', 'Midtown', '1018', '2', 'New York', '10001', 'New York', 'United States'),
    ('Birch Test Lane', 'Old Toronto', '1019', NULL, 'Toronto', 'M5A 1A1', 'Ontario', 'Canada'),
    ('Pine Test Road', 'Kitsilano', '1020', NULL, 'Vancouver', 'V6K 1A1', 'British Columbia', 'Canada'),

    -- Accommodation addresses (20)
    ('Calle Nube', 'Centro', '2001', NULL, 'Valle de Bravo', '51200', 'Estado de Mexico', 'Mexico'),
    ('Avenida Lago', 'Avandaro', '2002', NULL, 'Valle de Bravo', '51200', 'Estado de Mexico', 'Mexico'),
    ('Calle Sol', 'Centro', '2003', NULL, 'San Miguel de Allende', '37700', 'Guanajuato', 'Mexico'),
    ('Calle Mar', 'Centro', '2004', NULL, 'Puerto Vallarta', '48300', 'Jalisco', 'Mexico'),
    ('Calle Arena', 'Zona Hotelera', '2005', NULL, 'Cancun', '77500', 'Quintana Roo', 'Mexico'),
    ('Calle Palma', 'Centro', '2006', NULL, 'Merida', '97000', 'Yucatan', 'Mexico'),
    ('Rue du Jardin', 'Marais', '2007', NULL, 'Paris', '75004', NULL, 'France'),
    ('Rue de la Colline', 'Presqu''ile', '2008', NULL, 'Lyon', '69002', NULL, 'France'),
    ('Rue du Port', 'Vieux Port', '2009', NULL, 'Marseille', '13001', NULL, 'France'),
    ('Rue des Vignes', 'Centre', '2010', NULL, 'Colmar', '68000', NULL, 'France'),
    ('Sonnenweg', 'Kreuzberg', '2011', NULL, 'Berlin', '10997', 'Berlin', 'Germany'),
    ('Waldweg', 'Altstadt', '2012', NULL, 'Heidelberg', '69117', 'Baden-Wurttemberg', 'Germany'),
    ('Bergweg', 'Maxvorstadt', '2013', NULL, 'Munich', '80333', 'Bavaria', 'Germany'),
    ('Seestrasse', 'Innenstadt', '2014', NULL, 'Hamburg', '20095', 'Hamburg', 'Germany'),
    ('Calle Brisa', 'Eixample', '2015', NULL, 'Barcelona', '08009', 'Catalonia', 'Spain'),
    ('Calle Luna', 'Centro', '2016', NULL, 'Madrid', '28013', 'Community of Madrid', 'Spain'),
    ('Via del Bosco', 'Centro', '2017', NULL, 'Florence', '50122', 'Tuscany', 'Italy'),
    ('Via della Luna', 'Trastevere', '2018', NULL, 'Rome', '00153', 'Lazio', 'Italy'),
    ('Example Mountain Drive', 'Capitol Hill', '2019', NULL, 'Denver', '80203', 'Colorado', 'United States'),
    ('Example Ocean Lane', 'South Beach', '2020', NULL, 'Miami Beach', '33139', 'Florida', 'United States')

RETURNING address_id, street, number_ext, city, country;

-- Confirm insertion of addersses per country.
SELECT country, COUNT(*) AS total_addresses
FROM address
GROUP BY country
ORDER BY country;