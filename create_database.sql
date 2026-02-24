CREATE DATABASE BankCashOrders;
GO

USE BankCashOrders;
GO

CREATE TABLE Физические_Лица (
    лицо_ID INT IDENTITY(1,1) PRIMARY KEY,
    имя NVARCHAR(50) NOT NULL,
    фамилия NVARCHAR(50) NOT NULL,
    отчество NVARCHAR(50),
    номер_телефона NVARCHAR(20) UNIQUE,
    e_mail NVARCHAR(100) UNIQUE
);
GO

CREATE TABLE Отделения (
    отделение_ID INT IDENTITY(1,1) PRIMARY KEY,
    адрес NVARCHAR(MAX) NOT NULL,
    номер_рабочего_телефона NVARCHAR(20),
    режим_работы NVARCHAR(MAX)
);
GO

CREATE TABLE Сотрудники (
    сотрудник_ID INT IDENTITY(1,1) PRIMARY KEY,
    отделение_ID INT NULL FOREIGN KEY REFERENCES Отделения(отделение_ID),
    лицо_ID INT NOT NULL UNIQUE FOREIGN KEY REFERENCES Физические_Лица(лицо_ID),
    должность NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE Клиенты (
    клиент_ID INT IDENTITY(1,1) PRIMARY KEY,
    лицо_ID INT NOT NULL UNIQUE FOREIGN KEY REFERENCES Физические_Лица(лицо_ID),
    серия_паспорта NVARCHAR(4) NOT NULL,
    номер_паспорта NVARCHAR(6) NOT NULL,
    CONSTRAINT UQ_Клиенты_Паспорт UNIQUE (серия_паспорта, номер_паспорта)
);
GO

CREATE TABLE Счета (
    счет_ID INT IDENTITY(1,1) PRIMARY KEY,
    клиент_ID INT NOT NULL FOREIGN KEY REFERENCES Клиенты(клиент_ID),
    номер_счета NVARCHAR(20) NOT NULL UNIQUE,
    баланс DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    валюта NVARCHAR(3) NOT NULL DEFAULT 'RUB'
);
GO

CREATE TABLE Инкассаторские_Машины (
    машина_ID INT IDENTITY(1,1) PRIMARY KEY,
    номер NVARCHAR(15) NOT NULL UNIQUE
);
GO

CREATE TABLE Инкассация_Входящая (
    инкассация_вх_ID INT IDENTITY(1,1) PRIMARY KEY,
    дата_доставки DATETIME2 NOT NULL,
    статус_доставки NVARCHAR(20) NOT NULL,
    сумма_инкассации DECIMAL(15, 2) NOT NULL,
    сотрудник_ID INT NOT NULL FOREIGN KEY REFERENCES Сотрудники(сотрудник_ID),
    машина_ID INT NOT NULL FOREIGN KEY REFERENCES Инкассаторские_Машины(машина_ID)
);
GO

CREATE TABLE Заказы (
    заказ_ID INT IDENTITY(1,1) PRIMARY KEY,
    отделение_ID INT NOT NULL FOREIGN KEY REFERENCES Отделения(отделение_ID),
    счет_ID INT NOT NULL FOREIGN KEY REFERENCES Счета(счет_ID),
    сумма DECIMAL(15, 2) NOT NULL,
    дата_создания DATETIME2 NOT NULL DEFAULT GETDATE(),
    дата_получения_план DATE NOT NULL,
    инкассация_вх_ID INT NULL FOREIGN KEY REFERENCES Инкассация_Входящая(инкассация_вх_ID)
);
GO

CREATE TABLE История_Статусов (
    статус_ID INT IDENTITY(1,1) PRIMARY KEY,
    заказ_ID INT NOT NULL FOREIGN KEY REFERENCES Заказы(заказ_ID),
    статус NVARCHAR(50) NOT NULL,
    причина NVARCHAR(MAX),
    timestamp DATETIME2 NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE Комиссии (
    комиссия_ID INT IDENTITY(1,1) PRIMARY KEY,
    заказ_ID INT NOT NULL FOREIGN KEY REFERENCES Заказы(заказ_ID),
    сумма DECIMAL(10, 2) NOT NULL,
    тип NVARCHAR(50) NOT NULL,
    дата_списания DATETIME2,
    статус NVARCHAR(20) NOT NULL DEFAULT 'ожидает'
);
GO

CREATE TABLE Уведомления (
    уведомление_ID INT IDENTITY(1,1) PRIMARY KEY,
    заказ_ID INT NOT NULL FOREIGN KEY REFERENCES Заказы(заказ_ID),
    тип_уведомления NVARCHAR(50) NOT NULL,
    текст NVARCHAR(MAX) NOT NULL,
    дата_отправки DATETIME2 NOT NULL DEFAULT GETDATE(),
    статус NVARCHAR(20) NOT NULL DEFAULT 'отправлено'
);
GO

CREATE TABLE Акты_Получения_ДС (
    акт_ID INT IDENTITY(1,1) PRIMARY KEY,
    заказ_ID INT NOT NULL UNIQUE FOREIGN KEY REFERENCES Заказы(заказ_ID),
    сотрудник_ID INT NOT NULL FOREIGN KEY REFERENCES Сотрудники(сотрудник_ID),
    дата_факт_выдачи DATETIME2 NOT NULL DEFAULT GETDATE(),
    сумма_выдана DECIMAL(15, 2) NOT NULL
);
GO

CREATE TABLE Отмена_Заказа (
    отмена_ID INT IDENTITY(1,1) PRIMARY KEY,
    заказ_ID INT NOT NULL UNIQUE FOREIGN KEY REFERENCES Заказы(заказ_ID),
    причина NVARCHAR(MAX) NOT NULL,
    дата_отмены DATETIME2 NOT NULL DEFAULT GETDATE(),
    инициатор NVARCHAR(20) NOT NULL CHECK (инициатор IN ('клиент', 'банк'))
);
GO

CREATE TABLE Просрочка_Заказа (
    просрочка_ID INT IDENTITY(1,1) PRIMARY KEY,
    заказ_ID INT NOT NULL UNIQUE FOREIGN KEY REFERENCES Заказы(заказ_ID),
    действие NVARCHAR(MAX),
    причина NVARCHAR(MAX) NOT NULL,
    дата_просрочки DATETIME2 NOT NULL DEFAULT GETDATE()
);
GO

PRINT 'База данных успешно создана!';
GO