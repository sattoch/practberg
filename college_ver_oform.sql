-- Полная очистка всех таблиц с обнулением счетчиков SERIAL
TRUNCATE TABLE
    rezultat_obrabotki,
    ispytanie,
    parametr,
    blok,
    izdelie,
    operator,
    tip_rezultata,
    vid_ispytaniya,
    vid_izdeliya,
    dolzhnost,
    otdel
RESTART IDENTITY CASCADE;
-- =====================================================================
-- БЛОК 1. ОЧИСТКА БАЗЫ И СОЗДАНИЕ ТАБЛИЦ
-- =====================================================================
DROP TABLE IF EXISTS rezultat_obrabotki CASCADE;
DROP TABLE IF EXISTS ispytanie CASCADE;
DROP TABLE IF EXISTS parametr CASCADE;
DROP TABLE IF EXISTS blok CASCADE;
DROP TABLE IF EXISTS izdelie CASCADE;
DROP TABLE IF EXISTS operator CASCADE;
DROP TABLE IF EXISTS tip_rezultata CASCADE;
DROP TABLE IF EXISTS vid_ispytaniya CASCADE;
DROP TABLE IF EXISTS vid_izdeliya CASCADE;
DROP TABLE IF EXISTS dolzhnost CASCADE;
DROP TABLE IF EXISTS otdel CASCADE;

-- 1. Таблица справочника отделов организации
CREATE TABLE otdel (
    id_otdela       SERIAL          PRIMARY KEY,
    naimenovanie    VARCHAR(100)    NOT NULL
);

COMMENT ON TABLE otdel IS 'Справочник отделов предприятия';
COMMENT ON COLUMN otdel.id_otdela IS 'Уникальный идентификатор отдела';
COMMENT ON COLUMN otdel.naimenovanie IS 'Название отдела';

-- 2. Таблица справочника должностей
CREATE TABLE dolzhnost (
    id_dolzhnosti   SERIAL          PRIMARY KEY,
    naimenovanie    VARCHAR(100)    NOT NULL
);

COMMENT ON TABLE dolzhnost IS 'Справочник должностей сотрудников';
COMMENT ON COLUMN dolzhnost.id_dolzhnosti IS 'Уникальный идентификатор должности';
COMMENT ON COLUMN dolzhnost.naimenovanie IS 'Название должности';

-- 3. Таблица операторов
CREATE TABLE operator (
    id_operatora    SERIAL          PRIMARY KEY,
    fio             VARCHAR(150)    NOT NULL,
    id_dolzhnosti   INT             NOT NULL,
    id_otdela       INT             NOT NULL,

    CONSTRAINT fk_operator_dolzhnost FOREIGN KEY (id_dolzhnosti)
        REFERENCES dolzhnost (id_dolzhnosti)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_operator_otdel FOREIGN KEY (id_otdela)
        REFERENCES otdel (id_otdela)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

COMMENT ON TABLE operator IS 'Карточки сотрудников, проводящих испытания';
COMMENT ON COLUMN operator.id_operatora IS 'Уникальный идентификатор оператора';
COMMENT ON COLUMN operator.fio IS 'ФИО оператора';

-- 4. Таблица справочника видов изделий
CREATE TABLE vid_izdeliya (
    id_vida_izd     SERIAL          PRIMARY KEY,
    naimenovanie    VARCHAR(150)    NOT NULL,
    oboznachenie    VARCHAR(15)
);

COMMENT ON TABLE vid_izdeliya IS 'Справочник видов изделий по ФТБЦСК';
COMMENT ON COLUMN vid_izdeliya.id_vida_izd IS 'Уникальный идентификатор вида изделия';
COMMENT ON COLUMN vid_izdeliya.oboznachenie IS 'Обозначение по ФТБЦСК';

-- 5. Таблица справочника типов результатов
CREATE TABLE tip_rezultata (
    id_tipa         SERIAL          PRIMARY KEY,
    naimenovanie    VARCHAR(30)     NOT NULL,
    min_znach       SMALLINT        NOT NULL,
    max_znach       SMALLINT        NOT NULL,
    podpis_min      VARCHAR(30),
    podpis_max      VARCHAR(30),

    CONSTRAINT chk_tip_rezultata_range CHECK (min_znach <= max_znach)
);

COMMENT ON TABLE tip_rezultata IS 'Справочник типов результатов';
COMMENT ON COLUMN tip_rezultata.min_znach IS 'Минимально допустимое значение результата';
COMMENT ON COLUMN tip_rezultata.max_znach IS 'Максимально допустимое значение результата';

-- 6. Таблица карточек конкретных изделий
CREATE TABLE izdelie (
    id_izdeliya     SERIAL          PRIMARY KEY,
    id_vida_izd     INT             NOT NULL,
    zavodskoy_nomer VARCHAR(50)     NOT NULL UNIQUE,
    data_izg        DATE            NOT NULL,

    CONSTRAINT fk_izdelie_vid FOREIGN KEY (id_vida_izd)
        REFERENCES vid_izdeliya (id_vida_izd)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

COMMENT ON TABLE izdelie IS 'Реестр физических изделий (приборов)';
COMMENT ON COLUMN izdelie.zavodskoy_nomer IS 'Уникальный заводской номер изделия';
COMMENT ON COLUMN izdelie.data_izg IS 'Дата изготовления изделия';

-- 7. Таблица справочника видов испытаний
CREATE TABLE vid_ispytaniya (
    id_vida_isp     SERIAL          PRIMARY KEY,
    naimenovanie    VARCHAR(50)     NOT NULL,
    opisanie        TEXT
);

COMMENT ON TABLE vid_ispytaniya IS 'Справочник видов испытаний (наладочные, АИ, ПСИ, КИ)';
COMMENT ON COLUMN vid_ispytaniya.naimenovanie IS 'Название вида испытания';

-- 8. Таблица журнала испытаний
CREATE TABLE ispytanie (
    id_ispytaniya   SERIAL          PRIMARY KEY,
    id_izdeliya     INT             NOT NULL,
    id_vida_isp     INT             NOT NULL,
    id_operatora    INT             NOT NULL,

    CONSTRAINT fk_ispytanie_izdelie FOREIGN KEY (id_izdeliya)
        REFERENCES izdelie (id_izdeliya)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_ispytanie_vid FOREIGN KEY (id_vida_isp)
        REFERENCES vid_ispytaniya (id_vida_isp)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_ispytanie_operator FOREIGN KEY (id_operatora)
        REFERENCES operator (id_operatora)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

COMMENT ON TABLE ispytanie IS 'Журнал событий проведения испытаний';

-- 9. Таблица блоков изделия
CREATE TABLE blok (
    id_bloka        SERIAL          PRIMARY KEY,
    id_izdeliya     INT             NOT NULL,
    naimenovanie    VARCHAR(50)     NOT NULL,

    CONSTRAINT fk_blok_izdelie FOREIGN KEY (id_izdeliya)
        REFERENCES izdelie (id_izdeliya)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

COMMENT ON TABLE blok IS 'Блоки, из которых состоят изделия';

-- 10. Таблица параметров блока
CREATE TABLE parametr (
    id_parametra    SERIAL          PRIMARY KEY,
    id_bloka        INT             NOT NULL,
    id_tipa         INT             NOT NULL,
    naimenovanie    VARCHAR(30)     NOT NULL,

    CONSTRAINT fk_parametr_blok FOREIGN KEY (id_bloka)
        REFERENCES blok (id_bloka)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_parametr_tip FOREIGN KEY (id_tipa)
        REFERENCES tip_rezultata (id_tipa)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

COMMENT ON TABLE parametr IS 'Параметры блоков (номер модуля, версия, код загрузки)';

-- 11. Таблица результатов обработки
CREATE TABLE rezultat_obrabotki (
    id_rezultata    SERIAL          PRIMARY KEY,
    id_ispytaniya   INT             NOT NULL,
    id_parametra    INT             NOT NULL,
    znachenie       SMALLINT        NOT NULL,
    data_obrabotki  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_rezultat_ispytanie FOREIGN KEY (id_ispytaniya)
        REFERENCES ispytanie (id_ispytaniya)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_rezultat_parametr FOREIGN KEY (id_parametra)
        REFERENCES parametr (id_parametra)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

COMMENT ON TABLE rezultat_obrabotki IS 'Журнал фактических замеров параметров';
COMMENT ON COLUMN rezultat_obrabotki.znachenie IS 'Числовой результат замера (проверяется триггером)';


-- =====================================================================
-- БЛОК 2. ЗАПОЛНЕНИЕ СПРАВОЧНИКОВ И ТЕСТОВЫХ ТАБЛИЦ 
-- =====================================================================

-- 1. Заполнение справочника отделов (5 записей)
INSERT INTO otdel (naimenovanie) VALUES
    ('Отдел телеметрии'),
    ('Отдел гироскопии'),
    ('Отдел антенных устройств'),
    ('Отдел питания'),
    ('Отдел контроля качества');

-- 2. Заполнение справочника должностей (5 записей)
INSERT INTO dolzhnost (naimenovanie) VALUES
    ('Инженер-испытатель'),
    ('Ведущий инженер'),
    ('Начальник отдела'),
    ('Техник'),
    ('Инженер-аналитик');

-- 3. Заполнение операторов (5 записей)
INSERT INTO operator (fio, id_dolzhnosti, id_otdela) VALUES
    ('Смирнов А.В.', 1, 1),
    ('Кузнецов Д.С.', 2, 2),
    ('Попов Е.А.', 1, 3),
    ('Соколов И.М.', 4, 4),
    ('Лебедев К.О.', 5, 5);

-- 4. Заполнение видов изделий (5 записей)
INSERT INTO vid_izdeliya (naimenovanie, oboznachenie) VALUES
    ('Блок телеметрии', 'ФТБЦСК-001'),
    ('Гироскоп', 'ФТБЦСК-002'),
    ('Антенный модуль', 'ФТБЦСК-003'),
    ('Блок питания', 'ФТБЦСК-004'),
    ('Контроллер', 'ФТБЦСК-005');

-- 5. Заполнение карточек изделий (5 записей)
INSERT INTO izdelie (id_vida_izd, zavodskoy_nomer, data_izg) VALUES
    (1, 'TM-0001', '2026-01-10'),
    (2, 'GR-0002', '2026-01-15'),
    (3, 'AN-0003', '2026-02-01'),
    (4, 'BP-0004', '2026-02-10'),
    (5, 'CT-0005', '2026-02-20');

-- 6. Заполнение видов испытаний 
INSERT INTO vid_ispytaniya (naimenovanie, opisanie) VALUES
    ('Наладочные', 'Первичная настройка оборудования'),
    ('АИ', 'Автономные испытания'),
    ('ПСИ', 'Приёмо-сдаточные испытания'),
    ('КИ', 'Комплексные испытания');

-- 7. Заполнение справочника типов результатов 
INSERT INTO tip_rezultata (naimenovanie, min_znach, max_znach, podpis_min, podpis_max) VALUES
    ('Номер модуля', 0, 1, 'основной', 'резервный'),
    ('Номер версии', 0, 1, 'не соответствует', 'соответствует'),
    ('Код загрузки', 0, 15, NULL, NULL);

-- 8. Заполнение блоков (5 записей)
INSERT INTO blok (id_izdeliya, naimenovanie) VALUES
    (1, 'Блок телеметрии (основа)'),
    (2, 'Гироскоп (основа)'),
    (3, 'Антенный модуль (основа)'),
    (4, 'Блок питания (основа)'),
    (5, 'Контроллер (основа)');

-- 9. Заполнение параметров (По 3 параметра на каждый блок = 15 записей)
-- Для блока 1 (id_bloka=1)
INSERT INTO parametr (id_bloka, id_tipa, naimenovanie) VALUES
    (1, 1, 'номер модуля'),
    (1, 2, 'номер версии'),
    (1, 3, 'код загрузки');

-- Для блока 2 (id_bloka=2)
INSERT INTO parametr (id_bloka, id_tipa, naimenovanie) VALUES
    (2, 1, 'номер модуля'),
    (2, 2, 'номер версии'),
    (2, 3, 'код загрузки');

-- Для блока 3 (id_bloka=3)
INSERT INTO parametr (id_bloka, id_tipa, naimenovanie) VALUES
    (3, 1, 'номер модуля'),
    (3, 2, 'номер версии'),
    (3, 3, 'код загрузки');

-- Для блока 4 (id_bloka=4)
INSERT INTO parametr (id_bloka, id_tipa, naimenovanie) VALUES
    (4, 1, 'номер модуля'),
    (4, 2, 'номер версии'),
    (4, 3, 'код загрузки');

-- Для блока 5 (id_bloka=5)
INSERT INTO parametr (id_bloka, id_tipa, naimenovanie) VALUES
    (5, 1, 'номер модуля'),
    (5, 2, 'номер версии'),
    (5, 3, 'код загрузки');

-- 10. Заполнение журнала испытаний (5 записей)
INSERT INTO ispytanie (id_izdeliya, id_vida_isp, id_operatora) VALUES
    (1, 3, 1), -- ПСИ для TM-0001 (Оператор: Смирнов)
    (2, 2, 2), -- АИ для GR-0002 (Оператор: Кузнецов)
    (3, 1, 3), -- Наладочные для AN-0003 (Оператор: Попов)
    (4, 4, 4), -- КИ для BP-0004 (Оператор: Соколов)
    (5, 3, 5); -- ПСИ для CT-0005 (Оператор: Лебедев)

-- 11. Заполнение результатов обработки (15 записей)
-- id_parametra 1: номер модуля (0-1)
-- id_parametra 2: номер версии (0-1)
-- id_parametra 3: код загрузки (0-15)

-- Результаты для Испытания 1 (ПСИ)
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie) VALUES
    (1, 1, 0),  -- номер модуля: основной (0)
    (1, 2, 1),  -- номер версии: соответствует (1)
    (1, 3, 12); -- код загрузки: 12

-- Результаты для Испытания 2 (АИ)
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie) VALUES
    (2, 4, 1),  -- номер модуля: резервный (1)
    (2, 5, 0),  -- номер версии: не соответствует (0)
    (2, 6, 8);  -- код загрузки: 8

-- Результаты для Испытания 3 (Наладочные)
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie) VALUES
    (3, 7, 0),  -- номер модуля: основной (0)
    (3, 8, 1),  -- номер версии: соответствует (1)
    (3, 9, 5);  -- код загрузки: 5

-- Результаты для Испытания 4 (КИ)
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie) VALUES
    (4, 10, 1), -- номер модуля: резервный (1)
    (4, 11, 1), -- номер версии: соответствует (1)
    (4, 12, 15);-- код загрузки: 15 (граничное значение)

-- Результаты для Испытания 5 (ПСИ)
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie) VALUES
    (5, 13, 0), -- номер модуля: основной (0)
    (5, 14, 0), -- номер версии: не соответствует (0)
    (5, 15, 0); -- код загрузки: 0


-- =====================================================================
-- БЛОК 3. ЗАПРОСЫ ВЫБОРКИ ДАННЫХ
-- =====================================================================

-- 31. Вывести результаты обработки по виду изделия.
-- Бизнес-логика: Соединяем результаты с испытаниями, изделиями и видами изделий для фильтрации.
SELECT
    v_izd.naimenovanie AS "Вид изделия",
    izd.zavodskoy_nomer AS "Заводской номер",
    par.naimenovanie AS "Параметр",
    rez.znachenie AS "Значение"
FROM
    rezultat_obrabotki rez
JOIN
    ispytanie isp ON rez.id_ispytaniya = isp.id_ispytaniya
JOIN
    izdelie izd ON isp.id_izdeliya = izd.id_izdeliya
JOIN
    vid_izdeliya v_izd ON izd.id_vida_izd = v_izd.id_vida_izd
JOIN
    parametr par ON rez.id_parametra = par.id_parametra
WHERE
    v_izd.naimenovanie = 'Блок телеметрии';


-- 32. Вывести данные по определённому виду испытаний (АИ, КИ) за заданный интервал времени.
-- Бизнес-логика: Фильтруем по названию вида испытания и диапазону времени обработки результата.
SELECT
    v_isp.naimenovanie AS "Тип испытания",
    izd.zavodskoy_nomer AS "Изделие",
    rez.data_obrabotki AS "Дата и время обработки"
FROM
    rezultat_obrabotki rez
JOIN
    ispytanie isp ON rez.id_ispytaniya = isp.id_ispytaniya
JOIN
    vid_ispytaniya v_isp ON isp.id_vida_isp = v_isp.id_vida_isp
JOIN
    izdelie izd ON isp.id_izdeliya = izd.id_izdeliya
WHERE
    v_isp.naimenovanie IN ('АИ', 'КИ')
    AND rez.data_obrabotki BETWEEN '2026-01-01' AND '2026-12-31';


-- 33. Вывести данные по ПСИ, проведённые определённым оператором.
-- Бизнес-логика: Фильтруем по ФИО оператора и названию испытания 'ПСИ'.
SELECT
    op.fio AS "Оператор",
    izd.zavodskoy_nomer AS "Изделие",
    par.naimenovanie AS "Параметр",
    rez.znachenie AS "Значение"
FROM
    rezultat_obrabotki rez
JOIN
    ispytanie isp ON rez.id_ispytaniya = isp.id_ispytaniya
JOIN
    operator op ON isp.id_operatora = op.id_operatora
JOIN
    vid_ispytaniya v_isp ON isp.id_vida_isp = v_isp.id_vida_isp
JOIN
    izdelie izd ON isp.id_izdeliya = izd.id_izdeliya
JOIN
    parametr par ON rez.id_parametra = par.id_parametra
WHERE
    op.fio = 'Смирнов А.В.'
    AND v_isp.naimenovanie = 'ПСИ';


-- 34. Вывод количества проведенных испытаний по каждому оператору.
-- Бизнес-логика: Агрегатный запрос с GROUP BY и сортировкой по убыванию количества.
SELECT
    op.fio AS "Оператор",
    COUNT(isp.id_ispytaniya) AS "Количество испытаний"
FROM
    operator op
LEFT JOIN
    ispytanie isp ON op.id_operatora = isp.id_operatora
GROUP BY
    op.fio
ORDER BY
    COUNT(isp.id_ispytaniya) DESC;


-- 35. Вывести ФИО и должность операторов, которые проводили испытания для конкретного вида изделия.
-- Бизнес-логика: Используем подзапрос в операторе IN, чтобы найти id операторов,
--                которые фигурируют в таблице испытаний для изделий нужного вида.
SELECT
    op.fio AS "Оператор",
    dol.naimenovanie AS "Должность"
FROM
    operator op
JOIN
    dolzhnost dol ON op.id_dolzhnosti = dol.id_dolzhnosti
WHERE
    op.id_operatora IN (
        SELECT
            isp.id_operatora
        FROM
            ispytanie isp
        JOIN
            izdelie izd ON isp.id_izdeliya = izd.id_izdeliya
        JOIN
            vid_izdeliya v_izd ON izd.id_vida_izd = v_izd.id_vida_izd
        WHERE
            v_izd.naimenovanie = 'Гироскоп'
    );


-- =====================================================================
-- БЛОК 4. ТРИГГЕРЫ 
-- =====================================================================

-- ТРИГГЕР Т1. Проверка допустимого кода загрузки
-- Назначение: Проверяет, что значение (например, код загрузки) не выходит за рамки допустимого диапазона.
-- Входные параметры: нет (вызывается автоматически)
-- Выходные параметры: нет (возвращает NEW или прерывает транзакцию)
-- Логика срабатывания: BEFORE INSERT OR UPDATE. Подтягивает min_znach и max_znach
--                      из таблицы tip_rezultata через id_parametra. Если znachenie
--                      выходит за рамки, вызывает RAISE EXCEPTION.
CREATE OR REPLACE FUNCTION fn_check_value()
RETURNS TRIGGER AS $$
DECLARE
    v_min       SMALLINT;
    v_max       SMALLINT;
    v_tip_name  VARCHAR(30);
BEGIN
    SELECT
        tr.min_znach,
        tr.max_znach,
        tr.naimenovanie
    INTO
        v_min,
        v_max,
        v_tip_name
    FROM
        parametr p
    JOIN
        tip_rezultata tr ON p.id_tipa = tr.id_tipa
    WHERE
        p.id_parametra = NEW.id_parametra;

    IF NEW.znachenie < v_min OR NEW.znachenie > v_max THEN
        RAISE EXCEPTION 'ОШИБКА Т1: Значение % вне диапазона (% до %) для типа "%"',
            NEW.znachenie, v_min, v_max, v_tip_name;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_value
BEFORE INSERT OR UPDATE ON rezultat_obrabotki
FOR EACH ROW
EXECUTE FUNCTION fn_check_value();


-- ТРИГГЕР Т2. Автоматическое заполнение даты обработки
-- Назначение: Устанавливает текущую дату и время, если они не были переданы оператором.
-- Входные параметры: нет
-- Выходные параметры: нет
-- Логика срабатывания: BEFORE INSERT. Проверяет поле data_obrabotki.
--                      Если оно IS NULL, присваивает CURRENT_TIMESTAMP.
CREATE OR REPLACE FUNCTION fn_set_date()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.data_obrabotki IS NULL THEN
        NEW.data_obrabotki := CURRENT_TIMESTAMP;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_set_date
BEFORE INSERT ON rezultat_obrabotki
FOR EACH ROW
EXECUTE FUNCTION fn_set_date();


-- ТРИГГЕР Т3. Защита от удаления испытания с результатами
-- Назначение: Запрещает удаление записи из таблицы ispytanie, если для неё уже есть результаты.
-- Входные параметры: нет (вызывается автоматически при DELETE)
-- Выходные параметры: нет (возвращает OLD или прерывает транзакцию)
-- Логика срабатывания: BEFORE DELETE. Проверяет наличие связанных строк в rezultat_obrabotki.
--                      Если записи найдены, вызывает RAISE EXCEPTION.
CREATE OR REPLACE FUNCTION fn_prevent_delete_ispytanie()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM rezultat_obrabotki
        WHERE id_ispytaniya = OLD.id_ispytaniya
    ) THEN
        RAISE EXCEPTION 'ОШИБКА Т3: Нельзя удалить испытание %, так как для него уже внесены результаты!',
            OLD.id_ispytaniya;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_delete_ispytanie
BEFORE DELETE ON ispytanie
FOR EACH ROW
EXECUTE FUNCTION fn_prevent_delete_ispytanie();

-- =====================================================================
-- ПРОВЕРКА РАБОТЫ ТРИГГЕРОВ. ДОПОЛНИТЕЛЬНЫЕ ТЕСТОВЫЕ ДАННЫЕ
-- =====================================================================
-- Дополнительное испытание для изделия TM-0001 (id_izdeliya = 1):
-- КИ (id_vida_isp = 4), оператор Кузнецов (id_operatora = 2).
-- Демонстрирует, что одно изделие может проходить несколько видов испытаний.
INSERT INTO ispytanie (id_izdeliya, id_vida_isp, id_operatora)
VALUES (1, 4, 2);
-- Результаты дополнительного испытания 
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie) VALUES
    (6, 1, 1),
    (6, 2, 1),
    (6, 3, 10);

-- ПРОВЕРКА ТРИГГЕРА Т1 (проверка диапазона)
-- Сценарий 1: код загрузки вне диапазона 0–15 (id_parametra = 3)
-- ОЖИДАЕТСЯ ОШИБКА:
-- "ОШИБКА Т1: Значение 99 вне диапазона (0 до 15) для типа "Код загрузки""
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie)
VALUES (1, 3, 99);
-- Сценарий 2: номер модуля вне диапазона 0–1 (id_parametra = 1)
-- ОЖИДАЕТСЯ ОШИБКА:
-- "ОШИБКА Т1: Значение 5 вне диапазона (0 до 1) для типа "Номер модуля""
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie)
VALUES (1, 1, 5);
-- Сценарий 3: UPDATE существующей записи на некорректное значение
-- ОЖИДАЕТСЯ ОШИБКА Т1 (триггер срабатывает на INSERT OR UPDATE)
UPDATE rezultat_obrabotki
SET znachenie = 99
WHERE id_rezultata = 3;

-- ПРОВЕРКА ТРИГГЕРА Т2 (автозаполнение даты)
-- Явно передаём NULL в data_obrabotki — триггер Т2 подставит CURRENT_TIMESTAMP
INSERT INTO rezultat_obrabotki (id_ispytaniya, id_parametra, znachenie, data_obrabotki)
VALUES (6, 1, 0, NULL);
-- Убеждаемся, что дата заполнена автоматически (не NULL)
SELECT
    id_rezultata,
    data_obrabotki
FROM
    rezultat_obrabotki
WHERE
    id_ispytaniya = 6
ORDER BY
    id_rezultata DESC
LIMIT 1;

-- ПРОВЕРКА ТРИГГЕРА Т3 (защита от удаления)
-- У испытания id_ispytaniya = 1 есть результаты → удаление запрещено
-- ОЖИДАЕТСЯ ОШИБКА:
-- "ОШИБКА Т3: Нельзя удалить испытание 1, так как для него уже внесены результаты!"
DELETE FROM ispytanie
WHERE id_ispytaniya = 1;
-- Для сравнения: удаление испытания без результатов должно пройти успешно.
-- Создаём «пустое» испытание и удаляем его:
INSERT INTO ispytanie (id_izdeliya, id_vida_isp, id_operatora)
VALUES (5, 1, 1);

DELETE FROM ispytanie
WHERE id_ispytaniya = (SELECT MAX(id_ispytaniya) FROM ispytanie);


-- =====================================================================
-- БЛОК 5. ХРАНИМЫЕ ПРОЦЕДУРЫ
-- =====================================================================

-- ХРАНИМАЯ ПРОЦЕДУРА П1. Вывод результатов изделия по виду испытания
-- Назначение: Возвращает таблицу с результатами испытаний конкретного вида.
-- Входные параметры:
--   IN p_isp_name VARCHAR - название вида испытания (например, 'ПСИ')
-- Выходные параметры:
--   OUT TABLE(izdelie VARCHAR, parametr VARCHAR, znachenie SMALLINT)
-- Логика: Соединяет таблицы результатов, испытаний, изделий и параметров,
--         фильтруя по переданному названию вида испытания.
CREATE OR REPLACE FUNCTION get_results_by_isp(
    IN p_isp_name VARCHAR
)
RETURNS TABLE(
    izdelie VARCHAR,
    parametr VARCHAR,
    znachenie SMALLINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        izd.zavodskoy_nomer,
        par.naimenovanie,
        rez.znachenie
    FROM
        rezultat_obrabotki rez
    JOIN
        ispytanie isp ON rez.id_ispytaniya = isp.id_ispytaniya
    JOIN
        vid_ispytaniya v_isp ON isp.id_vida_isp = v_isp.id_vida_isp
    JOIN
        izdelie izd ON isp.id_izdeliya = izd.id_izdeliya
    JOIN
        parametr par ON rez.id_parametra = par.id_parametra
    WHERE
        v_isp.naimenovanie = p_isp_name;
END;
$$ LANGUAGE plpgsql;


-- ХРАНИМАЯ ПРОЦЕДУРА П2. Вывод ПСИ определенного оператора
-- Назначение: Возвращает список приемо-сдаточных испытаний (ПСИ), проведенных оператором.
-- Входные параметры:
--   IN p_fio VARCHAR - ФИО оператора
-- Выходные параметры:
--   OUT TABLE(fio VARCHAR, izdelie VARCHAR, data_obrabotki TIMESTAMP)
-- Логика: Фильтрует испытания по ФИО оператора и названию 'ПСИ',
--         возвращает заводские номера изделий и время обработки.
CREATE OR REPLACE FUNCTION get_psi_by_operator(
    IN p_fio VARCHAR
)
RETURNS TABLE(
    fio VARCHAR,
    izdelie VARCHAR,
    data_obrabotki TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        op.fio,
        izd.zavodskoy_nomer,
        rez.data_obrabotki
    FROM
        ispytanie isp
    JOIN
        operator op ON isp.id_operatora = op.id_operatora
    JOIN
        vid_ispytaniya v_isp ON isp.id_vida_isp = v_isp.id_vida_isp
    JOIN
        izdelie izd ON isp.id_izdeliya = izd.id_izdeliya
    JOIN
        rezultat_obrabotki rez ON isp.id_ispytaniya = rez.id_ispytaniya
    WHERE
        op.fio = p_fio
        AND v_isp.naimenovanie = 'ПСИ';
END;
$$ LANGUAGE plpgsql;


-- ХРАНИМАЯ ПРОЦЕДУРА П3. Статистика работы оператора
-- Назначение: Возвращает общее количество испытаний и внесенных результатов для указанного оператора.
-- Входные параметры:
--   IN p_fio VARCHAR - ФИО оператора
-- Выходные параметры:
--   OUT TABLE(total_isp BIGINT, total_rez BIGINT)
-- Логика: Объединяет оператора с испытаниями и результатами, подсчитывает уникальные испытания
--         и общее число замеров.
CREATE OR REPLACE FUNCTION get_operator_stats(
    IN p_fio VARCHAR
)
RETURNS TABLE(
    total_isp BIGINT,
    total_rez BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        COUNT(DISTINCT isp.id_ispytaniya),
        COUNT(rez.id_rezultata)
    FROM
        operator op
    LEFT JOIN
        ispytanie isp ON op.id_operatora = isp.id_operatora
    LEFT JOIN
        rezultat_obrabotki rez ON isp.id_ispytaniya = rez.id_ispytaniya
    WHERE
        op.fio = p_fio;
END;
$$ LANGUAGE plpgsql;



-- =====================================================================
-- БЛОК 6. РОЛИ И ПРАВА ДОСТУПА (DCL / АДМИНИСТРИРОВАНИЕ)
-- =====================================================================
-- Создание ролей-пользователей
CREATE ROLE admin_db      WITH LOGIN PASSWORD 'admin123' SUPERUSER;
CREATE ROLE operator_test WITH LOGIN PASSWORD 'oper123';
CREATE ROLE analyst       WITH LOGIN PASSWORD 'anal123';

-- Даем всем ролям право подключаться к текущей базе данных
DO $$
BEGIN
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO admin_db, operator_test, analyst', current_database());
END $$;

-- Даем ролям право использовать схему public
GRANT USAGE ON SCHEMA public TO admin_db, operator_test, analyst;

-- 1. Администратор БД: чтение и изменение всех данных + управление объектами
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_db;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_db;

-- 2. Оператор-испытатель:
--    чтение справочников (вид испытания, вид изделия, блоки/параметры)
--    и запись/обновление испытаний, результатов и блоков
GRANT SELECT ON vid_ispytaniya, vid_izdeliya, blok, parametr, operator TO operator_test;
GRANT INSERT, UPDATE ON ispytanie, rezultat_obrabotki, blok, parametr TO operator_test;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO operator_test;
-- Запрещаем оператору удалять записи и менять справочники
REVOKE DELETE ON ALL TABLES IN SCHEMA public FROM operator_test;
REVOKE INSERT, UPDATE, DELETE ON vid_ispytaniya, vid_izdeliya, operator, dolzhnost, otdel, tip_rezultata FROM operator_test;

-- 3. Инженер-аналитик:
--    только чтение видов испытаний, видов изделий и параметров
GRANT SELECT ON vid_ispytaniya, vid_izdeliya, parametr TO analyst;
GRANT SELECT ON rezultat_obrabotki TO analyst;
-- Явно отзываем любые права на изменение данных
REVOKE INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public FROM analyst;
