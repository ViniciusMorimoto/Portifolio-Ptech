USE LP2;
	CREATE TABLE GENERO(
		id_genero int NOT NULL IDENTITY(1,1) PRIMARY KEY,
		nome_genero varchar(80) NOT NULL
	);
	CREATE TABLE LIVRO(
		id_livro int NOT NULL IDENTITY(1,1) PRIMARY KEY,
		titulo varchar(255) NOT NULL,
		nome_autor varchar(150) NOT NULL,
		ano_publicacao varchar(4) NOT NULL,
		id_genero int FOREIGN KEY REFERENCES GENERO(id_genero)
	);
	CREATE TABLE USUARIO(
		id_usuario int NOT NULL IDENTITY(1,1) PRIMARY KEY,
		nome_completo varchar(200) NOT NULL,
		email varchar (150) NOT NULL,
		telefone varchar (15),
		endereco varchar(255)
	);
	CREATE TABLE EMPRESTIMO(
		id_emprestimo int NOT NULL IDENTITY(1,1) PRIMARY KEY,
		id_livro int FOREIGN KEY REFERENCES LIVRO(id_livro),
		id_usuario int FOREIGN KEY REFERENCES USUARIO(id_usuario),
		data_emprestimo date NOT NULL,
		data_devolucao date
	);

	INSERT INTO GENERO
	(nome_genero)
	VALUES
	('Ficção'),
	('Fantasia'),
	('Infantil'),
	('Romance'),
	('Realismo'),
	('Biografia'),
	('Comédia'),
	('Drama');
		
	INSERT INTO LIVRO
	(titulo, nome_autor,ano_publicacao, id_genero)
	VALUES
		('Dom Quixote ','Miguel de Cervantes','1605','4'),
		('1984','George Orwell','1949','1'),
		('O senhor dos anéis', 'J.R.R. Tolkien','1954','2'),
		('Dom Casmurro','Machado de Assis','1899','4'),
		('O pequeno príncipe' ,'Antoine de saint-Exupéry ','1943 ','3'),
		('E não sobrou nenhum','Agatha Christie','2014','4'),
		('Cem anos de solidão','Gabriel Garcia Marquez','1967','5'),
		('O lado feio do amor','Colleen Hoover','2015','4'),
		('A História da minha vida','Helen Keller ','1903 ','6'),
		('Orgulho e Preconceito','Jane Austen','1813','4');

	INSERT INTO USUARIO
	(nome_completo, email, telefone, endereco)
	VALUES
		('Ana Silva ','ana.silva@email.com','998654343','Rua das Flores, 123'),
		('Carlos Pereira','carlos.pereira@email.com','987765432','Av. Central, 456'),
		('Beatriz Souza','beatriz.souza@email.com','985432167','Tv dos Pinheiros, 789'),
		('Eduardo Costa Martins','eduardocmartins@email.com','986789541','Rua das Palmeiras, 101'),
		('Mariana Almeida Lima','mari_al_lima@email.com','884567891','Rua do Sol, 202');

	INSERT INTO EMPRESTIMO
	(id_livro, id_usuario, data_emprestimo, data_devolucao)
	VALUES
		('1','1','01/02/2025','02/03/2025'),
		('3','2','03/03/2025','04/04/2025'),
		('4','3','05/03/2025','06/04/2025'),
		('2','4','07/04/2025','08/05/2025'),
		('1','1','03/05/2025',NULL),
		('3','5','04/06/2025',NULL),
		('4','1','04/06/2025',NULL),
		('10','3','01/07/2025',NULL);

	--ITEM 1
	SELECT 
		LIVRO.id_livro,
		LIVRO.titulo,
		LIVRO.nome_autor,
		LIVRO.ano_publicacao,
		GENERO.nome_genero
	FROM 
		LIVRO,GENERO
	WHERE 
		GENERO.id_genero = 4
	ORDER BY titulo;

	--ITEM 2
	SELECT 
		USUARIO.nome_completo,
		USUARIO.email,
		USUARIO.endereco,
		USUARIO.telefone,
		LIVRO.titulo,
		LIVRO.nome_autor,
		LIVRO.ano_publicacao,
		GENERO.nome_genero,
		data_emprestimo,
		data_devolucao
	FROM 
		LIVRO, USUARIO, EMPRESTIMO, GENERO
	WHERE LIVRO.id_livro   = EMPRESTIMO.id_livro
		AND LIVRO.id_genero = GENERO.id_genero
		AND USUARIO.id_usuario = EMPRESTIMO.id_usuario
		AND EMPRESTIMO.data_devolucao IS NULL
		ORDER BY USUARIO.nome_completo, EMPRESTIMO.data_emprestimo

	--ITEM 3
	SELECT 
		USUARIO.nome_completo,
		LIVRO.titulo,
		data_emprestimo,
		data_devolucao
	FROM 
		LIVRO, USUARIO, EMPRESTIMO
	WHERE LIVRO.id_livro   = EMPRESTIMO.id_livro
	  AND USUARIO.id_usuario = EMPRESTIMO.id_usuario
	  AND USUARIO.nome_completo = 'Mariana Almeida Lima';
	
	--ITEM 4
	SELECT COUNT(*) AS livros_nao_devolvidos
	FROM EMPRESTIMO
	WHERE data_devolucao IS NULL;
	
	--ITEM 5
	SELECT 
		USUARIO.nome_completo
	FROM 
		USUARIO, EMPRESTIMO
	WHERE 
		USUARIO.id_usuario = EMPRESTIMO.id_usuario
		AND EMPRESTIMO.data_devolucao IS NULL
		GROUP BY USUARIO.nome_completo
		ORDER BY USUARIO.nome_completo

	--ITEM 6
	SELECT LIVRO.titulo, COUNT(EMPRESTIMO.id_emprestimo) AS vezes_emprestado
	FROM LIVRO
	LEFT JOIN EMPRESTIMO ON LIVRO.id_livro = EMPRESTIMO.id_livro
	GROUP BY LIVRO.titulo
	ORDER BY vezes_emprestado DESC;

	--ITEM 7
	CREATE VIEW [Livros de Romance] AS
		SELECT titulo,nome_autor,ano_publicacao
		FROM LIVRO
		WHERE id_genero = 4;
			
	--ITEM 8
	CREATE FUNCTION DisponibilidadeLivro (@id_livro int, @data_prevista date)
		RETURNS varchar(1)
		AS
		BEGIN
			DECLARE @resultado varchar(1);
			DECLARE @data_devolucao date;

			SELECT TOP 1 @data_devolucao = data_devolucao
			FROM EMPRESTIMO
			WHERE id_livro = @id_livro
			ORDER BY data_devolucao DESC;

			IF @data_devolucao <= @data_prevista
				SET @resultado = 'S';
			ELSE
				SET @resultado = 'N';

			RETURN @resultado;
	END;
