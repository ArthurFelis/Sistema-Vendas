CREATE DATABASE IF NOT EXISTS db_sistema_vendas;

USE db_sistema_vendas;

-- 1. Tabela de Cargos
CREATE TABLE tb_cargo ( 
    cd_cargo INT AUTO_INCREMENT PRIMARY KEY,
    nm_cargo VARCHAR(50) NOT NULL,
    ds_cargo VARCHAR(200)
);

-- 2. Tabela de Formas de Pagamento
CREATE TABLE tb_forma_pagamento (
    cd_forma_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    nm_forma_pagamento VARCHAR(50) NOT NULL,
    fl_ativo BOOLEAN DEFAULT TRUE
);

-- 3. Tabela de Categorias de Produto
CREATE TABLE tb_categoria (
    cd_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nm_categoria VARCHAR(100) NOT NULL,
    ds_categoria VARCHAR(255)
);

-- 4. Tabela de Fornecedores
CREATE TABLE tb_fornecedor (
    cd_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    nm_razao_social VARCHAR(150) NOT NULL,
    nm_fantasia VARCHAR(100),
    st_fornecedor VARCHAR(20) DEFAULT 'Ativo'
);

-- 5. Tabela de Endereços
CREATE TABLE tb_endereco (
    cd_endereco INT AUTO_INCREMENT PRIMARY KEY,
    nm_logradouro VARCHAR(150) NOT NULL,
    nm_bairro VARCHAR(100),
    nm_cidade VARCHAR(100) NOT NULL,
    nm_estado VARCHAR(2) NOT NULL
);

-- 6. Tabela de Clientes
CREATE TABLE tb_cliente (
    cd_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nm_cliente VARCHAR(150) NOT NULL,
    dt_nascimento DATE,
    st_cliente VARCHAR(20) DEFAULT 'Adimplente',
    fl_ativo BOOLEAN DEFAULT TRUE
);

-- 7. Tabela Associativa Cliente <-> Endereco
CREATE TABLE tb_cliente_endereco (
    cd_cliente INT,
    cd_endereco INT,
    tp_endereco VARCHAR(50),

    PRIMARY KEY (cd_cliente, cd_endereco),

    FOREIGN KEY (cd_cliente)
        REFERENCES tb_cliente(cd_cliente),

    FOREIGN KEY (cd_endereco)
        REFERENCES tb_endereco(cd_endereco)
);

-- 8. Tabela de Funcionários
CREATE TABLE tb_funcionario (
    cd_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    cd_cargo INT NOT NULL,
    nm_funcionario VARCHAR(150) NOT NULL,
    dt_admissao DATE NOT NULL,
    vl_salario DECIMAL(10,2),

    FOREIGN KEY (cd_cargo)
        REFERENCES tb_cargo(cd_cargo)
);

-- 9. Tabela de Produtos
CREATE TABLE tb_produto (
    cd_produto INT AUTO_INCREMENT PRIMARY KEY,
    cd_categoria INT NOT NULL,
    cd_fornecedor INT NOT NULL,
    nm_produto VARCHAR(150) NOT NULL,
    vl_preco_venda DECIMAL(10,2) NOT NULL,
    st_produto VARCHAR(30) DEFAULT 'Disponível',

    FOREIGN KEY (cd_categoria)
        REFERENCES tb_categoria(cd_categoria),

    FOREIGN KEY (cd_fornecedor)
        REFERENCES tb_fornecedor(cd_fornecedor)
);

-- 10. Tabela de Histórico de Preços
CREATE TABLE tb_historico_preco (
    cd_historico INT AUTO_INCREMENT PRIMARY KEY,
    cd_produto INT NOT NULL,
    vl_preco_antigo DECIMAL(10,2),
    vl_preco_novo DECIMAL(10,2),
    dt_alteracao DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (cd_produto)
        REFERENCES tb_produto(cd_produto)
);

-- 11. Tabela de Estoque
CREATE TABLE tb_estoque (
    cd_estoque INT AUTO_INCREMENT PRIMARY KEY,
    cd_produto INT NOT NULL UNIQUE,
    qt_disponivel INT DEFAULT 0,
    dt_ultima_atualizacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (cd_produto)
        REFERENCES tb_produto(cd_produto)
);

-- 12. Tabela de Movimentação de Estoque
CREATE TABLE tb_movimentacao_estoque (
    cd_movimentacao INT AUTO_INCREMENT PRIMARY KEY,
    cd_produto INT NOT NULL,
    tp_movimentacao VARCHAR(20),
    qt_movimentada INT NOT NULL,
    dt_movimentacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    ds_motivo VARCHAR(255),

    FOREIGN KEY (cd_produto)
        REFERENCES tb_produto(cd_produto)
);

-- 13. Tabela de Venda
CREATE TABLE tb_venda (
    cd_venda INT AUTO_INCREMENT PRIMARY KEY,
    cd_cliente INT NOT NULL,
    cd_funcionario INT NOT NULL,
    dt_venda DATE NOT NULL,
    hr_venda TIME NOT NULL,
    vl_total_venda DECIMAL(10,2) DEFAULT 0.00,
    st_venda VARCHAR(30) DEFAULT 'Em Andamento',

    FOREIGN KEY (cd_cliente)
        REFERENCES tb_cliente(cd_cliente),

    FOREIGN KEY (cd_funcionario)
        REFERENCES tb_funcionario(cd_funcionario)
);

-- 14. Tabela de Itens da Venda
CREATE TABLE tb_item_venda (
    cd_item_venda INT AUTO_INCREMENT PRIMARY KEY,
    cd_venda INT NOT NULL,
    cd_produto INT NOT NULL,
    qt_item INT NOT NULL,
    vl_unitario DECIMAL(10,2) NOT NULL,

    vl_subtotal DECIMAL(10,2)
    GENERATED ALWAYS AS (qt_item * vl_unitario) STORED,

    FOREIGN KEY (cd_venda)
        REFERENCES tb_venda(cd_venda),

    FOREIGN KEY (cd_produto)
        REFERENCES tb_produto(cd_produto)
);

-- 15. Tabela de Pagamentos
CREATE TABLE tb_pagamento (
    cd_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    cd_venda INT NOT NULL,
    cd_forma_pagamento INT NOT NULL,
    dt_pagamento DATETIME DEFAULT CURRENT_TIMESTAMP,
    vl_pago DECIMAL(10,2) NOT NULL,
    st_pagamento VARCHAR(30) DEFAULT 'Concluído',

    FOREIGN KEY (cd_venda)
        REFERENCES tb_venda(cd_venda),

    FOREIGN KEY (cd_forma_pagamento)
        REFERENCES tb_forma_pagamento(cd_forma_pagamento)
);

-- INSERTS

INSERT INTO tb_cargo (nm_cargo, ds_cargo)
VALUES
('Vendedor', 'Atendimento ao cliente e vendas diretas'),
('Gerente', 'Gestão da loja e equipe');

INSERT INTO tb_forma_pagamento (nm_forma_pagamento)
VALUES
('Cartão de Crédito'),
('PIX'),
('Dinheiro');

INSERT INTO tb_categoria (nm_categoria, ds_categoria)
VALUES
('Eletrônicos', 'Dispositivos de tecnologia e informática'),
('Acessórios', 'Cabos, capas e periféricos');

INSERT INTO tb_fornecedor (nm_razao_social, nm_fantasia)
VALUES
('Tech Corp S.A.', 'TechCorp'),
('GigaByte Distribuidora Ltda', 'GigaDistribuidora');

INSERT INTO tb_endereco (nm_logradouro, nm_bairro, nm_cidade, nm_estado)
VALUES
('Av. Ana Costa, 100', 'Gonzaga', 'Santos', 'SP'),
('Rua Carvalho de Mendonça, 200', 'Vila Belmiro', 'Santos', 'SP');

INSERT INTO tb_cliente (nm_cliente, dt_nascimento)
VALUES
('João Silva', '1990-05-15'),
('Maria Oliveira', '1985-10-22'),
('Carlos Mendes', '1995-02-10');

INSERT INTO tb_cliente_endereco (cd_cliente, cd_endereco, tp_endereco)
VALUES
(1, 1, 'Residencial'),
(2, 2, 'Comercial');

INSERT INTO tb_funcionario
(cd_cargo, nm_funcionario, dt_admissao, vl_salario)
VALUES
(1, 'Pedro Alves', '2022-01-10', 2500.00),
(2, 'Ana Costa', '2020-03-15', 5000.00);

INSERT INTO tb_produto
(cd_categoria, cd_fornecedor, nm_produto, vl_preco_venda)
VALUES
(1, 1, 'Smartphone X', 2500.00),
(1, 2, 'Notebook Pro', 4500.00),
(2, 1, 'Cabo USB-C', 50.00);

INSERT INTO tb_estoque (cd_produto, qt_disponivel)
VALUES
(1, 50),
(2, 20),
(3, 100);

INSERT INTO tb_venda
(cd_cliente, cd_funcionario, dt_venda, hr_venda, vl_total_venda, st_venda)
VALUES
(1, 1, '2023-10-01', '14:30:00', 2550.00, 'Finalizada'),
(2, 1, '2023-10-02', '10:00:00', 4500.00, 'Finalizada');

INSERT INTO tb_item_venda
(cd_venda, cd_produto, qt_item, vl_unitario)
VALUES
(1, 1, 1, 2500.00),
(1, 3, 1, 50.00),
(2, 2, 1, 4500.00);

INSERT INTO tb_pagamento
(cd_venda, cd_forma_pagamento, vl_pago)
VALUES
(1, 1, 2550.00),
(2, 2, 4500.00);

DELIMITER //

-- Trigger de baixa de estoque
CREATE TRIGGER trg_baixa_estoque
AFTER INSERT ON tb_item_venda
FOR EACH ROW
BEGIN

    UPDATE tb_estoque
    SET
        qt_disponivel = qt_disponivel - NEW.qt_item,
        dt_ultima_atualizacao = NOW()
    WHERE cd_produto = NEW.cd_produto;

    INSERT INTO tb_movimentacao_estoque
    (cd_produto, tp_movimentacao, qt_movimentada, ds_motivo)
    VALUES
    (
        NEW.cd_produto,
        'Saída',
        NEW.qt_item,
        CONCAT('Venda ID: ', NEW.cd_venda)
    );

END //

-- Trigger de histórico de preço
CREATE TRIGGER trg_historico_preco
AFTER UPDATE ON tb_produto
FOR EACH ROW
BEGIN

    IF OLD.vl_preco_venda <> NEW.vl_preco_venda THEN

        INSERT INTO tb_historico_preco
        (cd_produto, vl_preco_antigo, vl_preco_novo)
        VALUES
        (
            NEW.cd_produto,
            OLD.vl_preco_venda,
            NEW.vl_preco_venda
        );

    END IF;

END //

-- Trigger de bloqueio de exclusão
CREATE TRIGGER trg_bloqueia_exclusao_venda
BEFORE DELETE ON tb_venda
FOR EACH ROW
BEGIN

    IF OLD.st_venda = 'Finalizada' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Erro: Não é permitido excluir uma venda já finalizada e processada!';

    END IF;

END //

-- Procedure abrir venda
CREATE PROCEDURE sp_abrir_venda(
    IN p_cd_cliente INT,
    IN p_cd_funcionario INT,
    OUT p_cd_venda_gerada INT
)
BEGIN

    INSERT INTO tb_venda
    (cd_cliente, cd_funcionario, dt_venda, hr_venda, st_venda)
    VALUES
    (
        p_cd_cliente,
        p_cd_funcionario,
        CURDATE(),
        CURTIME(),
        'Em Andamento'
    );

    SET p_cd_venda_gerada = LAST_INSERT_ID();

END //

-- Procedure inserir item venda
CREATE PROCEDURE sp_inserir_item_venda(
    IN p_cd_venda INT,
    IN p_cd_produto INT,
    IN p_qt_item INT
)
BEGIN

    DECLARE v_preco DECIMAL(10,2);

    SELECT vl_preco_venda
    INTO v_preco
    FROM tb_produto
    WHERE cd_produto = p_cd_produto;

    INSERT INTO tb_item_venda
    (cd_venda, cd_produto, qt_item, vl_unitario)
    VALUES
    (
        p_cd_venda,
        p_cd_produto,
        p_qt_item,
        v_preco
    );

    UPDATE tb_venda
    SET vl_total_venda =
        vl_total_venda + (p_qt_item * v_preco)
    WHERE cd_venda = p_cd_venda;

END //

-- Procedure reajustar preços
CREATE PROCEDURE sp_reajustar_precos_categoria(
    IN p_cd_categoria INT,
    IN p_percentual DECIMAL(5,2)
)
BEGIN

    DECLARE v_fator_multiplicacao DECIMAL(10,4);

    SET v_fator_multiplicacao =
        1 + (p_percentual / 100);

    UPDATE tb_produto
    SET vl_preco_venda =
        vl_preco_venda * v_fator_multiplicacao
    WHERE cd_categoria = p_cd_categoria;

END //

DELIMITER ;

-- CONSULTAS

SELECT
    p.cd_produto,
    p.nm_produto,
    c.nm_categoria,
    f.nm_fantasia AS nm_fornecedor,
    p.vl_preco_venda
FROM tb_produto p
INNER JOIN tb_categoria c
    ON p.cd_categoria = c.cd_categoria
INNER JOIN tb_fornecedor f
    ON p.cd_fornecedor = f.cd_fornecedor;

SELECT
    cli.nm_cliente,
    v.cd_venda,
    v.dt_venda,
    v.vl_total_venda
FROM tb_cliente cli
LEFT JOIN tb_venda v
    ON cli.cd_cliente = v.cd_cliente;

SELECT
    v.cd_venda,
    v.dt_venda,
    v.vl_total_venda,
    func.nm_funcionario
FROM tb_venda v
RIGHT JOIN tb_funcionario func
    ON v.cd_funcionario = func.cd_funcionario;

SELECT
    v.cd_venda,
    cli.nm_cliente,
    p.nm_produto,
    iv.qt_item,
    iv.vl_subtotal
FROM tb_venda v
JOIN tb_cliente cli
    ON v.cd_cliente = cli.cd_cliente
JOIN tb_item_venda iv
    ON v.cd_venda = iv.cd_venda
JOIN tb_produto p
    ON iv.cd_produto = p.cd_produto
ORDER BY v.cd_venda;

-- TESTES

SELECT
    nm_produto,
    vl_preco_venda
FROM tb_produto
WHERE cd_produto = 1;

UPDATE tb_produto
SET vl_preco_venda = 2750.00
WHERE cd_produto = 1;

SELECT * FROM tb_historico_preco;

SELECT
    p.nm_produto,
    e.qt_disponivel
FROM tb_estoque e
JOIN tb_produto p
    ON e.cd_produto = p.cd_produto
WHERE e.cd_produto = 2;

CALL sp_abrir_venda(1, 1, @v_venda_atual);

CALL sp_inserir_item_venda(@v_venda_atual, 2, 2);

CALL sp_inserir_item_venda(@v_venda_atual, 3, 5);

SELECT
    p.nm_produto,
    e.qt_disponivel
FROM tb_estoque e
JOIN tb_produto p
    ON e.cd_produto = p.cd_produto
WHERE e.cd_produto IN (2, 3);

SELECT
    cd_venda,
    dt_venda,
    vl_total_venda,
    st_venda
FROM tb_venda
WHERE cd_venda = @v_venda_atual;

CALL sp_reajustar_precos_categoria(1, 10.00);

SELECT
    nm_produto,
    vl_preco_venda
FROM tb_produto
WHERE cd_categoria = 1;

DELETE FROM tb_venda
WHERE cd_venda = 1;

DELETE FROM tb_item_venda
WHERE cd_venda = @v_venda_atual;

DELETE FROM tb_venda
WHERE cd_venda = @v_venda_atual;

SELECT *
FROM tb_venda
WHERE cd_venda = @v_venda_atual;