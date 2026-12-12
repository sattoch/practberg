-- БД хранит результаты испытаний изделий
-- Сущ-ют след виды испытаний: наладочные, АИ (автономные исп), ПСИ (приёмо-сдаточные исп), КИ (комплексные исп)
-- Для каждого изделия есть блоки и параметры (1блок - 3пар-ра): номер модуля, номер версии , код загрузки 
-- В процессе обработки, пар-рам присваивается результат: основной/резервный (для н.м.), соответствует/не соответствует (для н.в.), десятичное число от 0 до 15 (для к.з)
-- При выдаче фиксируют: ФИО оператора, должность, отдел, наим. вида изделия (ФТБЦСК), название испытания, дата и время обработки, наим блока пар-ров, пар-ры блока и результаты обработки пар-ров.

create table Otdel (
    id_otdela serial primary key,
    naimenovanie varchar(100) not null
);

create table Dolzhnost (
    id_dolzhnosti serial primary key,
    naimenovanie varchar(100) not null
);

create table Operator (
    id_operatora serial primary key,
    fio varchar(150) not null,
    id_dolzhnosti int not null references Dolzhnost(id_dolzhnosti),
    id_otdela int not null references Otdel(id_otdela)
);

create table Vid_izdeliya (
    id_vida_izd serial primary key, 
    naimenovanie varchar(150) not null, -- расшифр
    oboznachenie varchar(15) -- ФТБЦСК
);

create table Izdelie (
    id_izdeliya serial primary key,
    id_vida_izd int not null references Vid_izdeliya(id_vida_izd),
    zavodskoy_nomer varchar(50) not null unique,
    data_izg DATE not null
);

create table Vid_ispytaniya (
    id_vida_isp serial primary key,
    naimenovanie varchar(50) not null, -- наладочные, АИ, ПСИ, КИ
    opisanie TEXT
);

create table Ispytanie (
    id_ispytaniya serial primary key,
    id_izdeliya int not null references Izdelie(id_izdeliya) on delete cascade,
    id_vida_isp int not null references Vid_ispytaniya(id_vida_isp),
    id_operatora int not null references Operator(id_operatora)
);

create table Blok (
    id_bloka serial primary key,
    id_izdeliya int not null references Izdelie(id_izdeliya) on delete cascade,
    naimenovanie varchar(50) not null
);

create table Tip_rezultata (
    id_tipa serial primary key,
    naimenovanie varchar(30) not null, -- осн/рез, соответствие, код загрузки
	min_znach smallint not null, -- 0, 0, 0
	max_znach smallint not null, -- 1, 1, 15
	podpis_min varchar(30), -- основной, не соотв, null
	podpis_max varchar(30) -- резервный, соотв, null
);

create table Parametr (
    id_parametra serial primary key,
    id_bloka int not null references Blok(id_bloka) on delete cascade,
    id_tipa int not null references Tip_rezultata(id_tipa),
    naimenovanie varchar(30) not null -- номер модуля/номер версии/код загрузки
);

create table Rezultat_obrabotki (
    id_rezultata serial primary key,
    id_ispytaniya int not null references Ispytanie(id_ispytaniya) on delete cascade,
    id_parametra int not null references Parametr(id_parametra) on delete cascade,
    znachenie smallint not null,
	data_obrabotki timestamp default current_timestamp
);
