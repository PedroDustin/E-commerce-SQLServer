CREATE DATABASE Ecommerce;
GO

USE Ecommerce;
GO

CREATE TABLE Clientes (
    ClienteID INT IDENTITY(1,1) PRIMARY KEY,
    Nome VARCHAR(100) NOT NULL,
    Email VARCHAR(150) UNIQUE,
    DataCadastro DATETIME DEFAULT GETDATE()
);

CREATE TABLE Produtos (
    ProdutoID INT IDENTITY(1,1) PRIMARY KEY,
    NomeProduto VARCHAR(100),
    Preco DECIMAL(10,2),
    Estoque INT,
    CONSTRAINT CK_Produtos_Preco CHECK (Preco > 0)
);

CREATE TABLE Pedidos (
    PedidoID INT IDENTITY(1,1) PRIMARY KEY,
    ClienteID INT,
    DataPedido DATETIME,
    ValorTotal DECIMAL(10,2),
    CONSTRAINT FK_Pedidos_Clientes
    FOREIGN KEY (ClienteID) REFERENCES Clientes(ClienteID)
);

CREATE TABLE #LogAcessos (
    Usuario VARCHAR(50),
    DataHora DATETIME
);

CREATE TABLE Clientes_Historico (
    ClienteID INT,
    Nome VARCHAR(100),
    Email VARCHAR(150),
    DataCadastro DATETIME
);

INSERT INTO Clientes (Nome, Email)
VALUES ('Pedro Rodrigues', 'pedro@email.com');

INSERT INTO Produtos (NomeProduto, Preco, Estoque)
VALUES
('Mouse Gamer', 99.90, 20),
('Monitor 24 Polegadas', 899.90, 10),
('Teclado Básico', 149.90, 15);

INSERT INTO Pedidos (ClienteID, DataPedido, ValorTotal)
VALUES (1, GETDATE(), 999.80);

INSERT INTO Clientes_Historico (ClienteID, Nome, Email, DataCadastro)
SELECT ClienteID, Nome, Email, DataCadastro
FROM Clientes;

UPDATE Clientes
SET Email = 'novo_email@provedor.com'
WHERE ClienteID = 1;

UPDATE Produtos
SET Preco = Preco * 1.10;

UPDATE Produtos
SET NomeProduto = 'Teclado Mecânico',
    Estoque = 50
WHERE ProdutoID = 3;

UPDATE Produtos
SET Estoque = Estoque - 1
WHERE ProdutoID = 2;

DELETE FROM Pedidos
WHERE ClienteID = 5;

DELETE FROM Clientes
WHERE ClienteID = 5;

DELETE FROM Produtos
WHERE Estoque = 0
AND Preco < 10.00;

DELETE FROM Pedidos;

INSERT INTO Pedidos (ClienteID, DataPedido, ValorTotal)
VALUES
(1, GETDATE(), 0.00),
(1, GETDATE(), 0.00),
(1, GETDATE(), 0.00),
(1, GETDATE(), 0.00),
(1, GETDATE(), 120.00);

DELETE TOP (3)
FROM Pedidos
WHERE ValorTotal = 0.00;

DELETE TOP (10) PERCENT
FROM Pedidos;

WITH ClientesDuplicados AS (
    SELECT
        ClienteID,
        Email,
        DataCadastro,
        ROW_NUMBER() OVER (
            PARTITION BY Email
            ORDER BY DataCadastro ASC, ClienteID ASC
        ) AS Ordem
    FROM Clientes
    WHERE Email IS NOT NULL
)
DELETE TOP (1)
FROM Clientes
WHERE ClienteID IN (
    SELECT ClienteID
    FROM ClientesDuplicados
    WHERE Ordem > 1
);

ALTER TABLE Clientes
ADD Telefone VARCHAR(20) NULL;

ALTER TABLE Produtos
ALTER COLUMN NomeProduto VARCHAR(250);

ALTER TABLE Clientes_Historico
DROP COLUMN DataCadastro;

ALTER TABLE Produtos
ADD CONSTRAINT DF_Produtos_Estoque
DEFAULT 0 FOR Estoque;

CREATE VIEW vw_ProdutosDisponiveis AS
SELECT
    NomeProduto,
    Preco
FROM Produtos
WHERE Estoque > 0;
GO

CREATE VIEW vw_ResumoPedidos AS
SELECT
    C.Nome,
    P.DataPedido,
    P.ValorTotal
FROM Clientes C
INNER JOIN Pedidos P
ON C.ClienteID = P.ClienteID;
GO

ALTER VIEW vw_ResumoPedidos AS
SELECT
    C.Nome,
    C.Email,
    P.DataPedido,
    P.ValorTotal
FROM Clientes C
INNER JOIN Pedidos P
ON C.ClienteID = P.ClienteID;
GO

CREATE VIEW vw_DadosSensiveis
WITH ENCRYPTION
AS
SELECT
    ClienteID,
    Nome,
    Email
FROM Clientes;
GO

DROP VIEW IF EXISTS vw_ProdutosDisponiveis;
GO

CREATE TABLE Tabela_Rascunho (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Observacao VARCHAR(100)
);

DROP TABLE Tabela_Rascunho;

CREATE TABLE ConfiguracoesAntigas (
    ConfiguracaoID INT IDENTITY(1,1) PRIMARY KEY,
    NomeConfiguracao VARCHAR(100)
);

DROP TABLE IF EXISTS ConfiguracoesAntigas;

ALTER TABLE Pedidos
DROP CONSTRAINT FK_Pedidos_Clientes;

DROP TABLE Clientes;