use dbAcademico;

CREATE TABLE TipoCurso (
    idTipoCurso   INT           NOT NULL IDENTITY(1,1),
    nomeTipo      VARCHAR(60)   NOT NULL,
 
    CONSTRAINT pk_TipoCurso PRIMARY KEY (idTipoCurso),
    CONSTRAINT u_nomeTipo   UNIQUE      (nomeTipo)
);

CREATE TABLE Curso (
    idCurso       INT           NOT NULL IDENTITY(1,1),
    nomeCurso     VARCHAR(100)  NOT NULL,
    sigla         VARCHAR(10)   NOT NULL,
    idTipoCurso   INT           NOT NULL,
 
    CONSTRAINT pk_Curso             PRIMARY KEY (idCurso),
    CONSTRAINT u_siglaCurso         UNIQUE      (sigla),
    CONSTRAINT fk_Curso_TipoCurso   FOREIGN KEY (idTipoCurso) REFERENCES TipoCurso(idTipoCurso)
);

CREATE TABLE Professor (
    idProfessor   INT           NOT NULL IDENTITY(1,1),
    nome          VARCHAR(100)  NOT NULL,
    email         VARCHAR(100)  NOT NULL,
    titulacao     VARCHAR(50)   NULL,
 
    CONSTRAINT pk_Professor   PRIMARY KEY (idProfessor),
    CONSTRAINT u_emailProf    UNIQUE      (email)
);

CREATE TABLE Disciplina (
    idDisciplina  INT           NOT NULL IDENTITY(1,1),
    nomeDisciplina VARCHAR(100) NOT NULL,
    cargaHoraria  INT           NOT NULL,
    idCurso       INT           NOT NULL,
    idProfessor   INT           NOT NULL,
 
    CONSTRAINT pk_Disciplina              PRIMARY KEY (idDisciplina),
    CONSTRAINT fk_Disciplina_Curso        FOREIGN KEY (idCurso)      REFERENCES Curso(idCurso),
    CONSTRAINT fk_Disciplina_Professor    FOREIGN KEY (idProfessor)  REFERENCES Professor(idProfessor),
    CONSTRAINT ck_cargaHoraria            CHECK       (cargaHoraria > 0)
);

CREATE TABLE Turma (
    idTurma       INT           NOT NULL IDENTITY(1,1),
    descricao     VARCHAR(50)   NOT NULL,   -- ex.: "ADS-2025-1"
    periodo       VARCHAR(10)   NOT NULL,   -- ex.: "2025/1"
    turno         VARCHAR(15)   NOT NULL,
    idCurso       INT           NOT NULL,
 
    CONSTRAINT pk_Turma           PRIMARY KEY (idTurma),
    CONSTRAINT fk_Turma_Curso     FOREIGN KEY (idCurso) REFERENCES Curso(idCurso),
    CONSTRAINT ck_turno           CHECK       (turno IN ('Matutino','Vespertino','Noturno','Integral'))
);

CREATE TABLE TurmaDisciplina (
    idTurma       INT NOT NULL,
    idDisciplina  INT NOT NULL,
 
    CONSTRAINT pk_TurmaDisciplina              PRIMARY KEY (idTurma, idDisciplina),
    CONSTRAINT fk_TurmaDisciplina_Turma        FOREIGN KEY (idTurma)      REFERENCES Turma(idTurma),
    CONSTRAINT fk_TurmaDisciplina_Disciplina   FOREIGN KEY (idDisciplina) REFERENCES Disciplina(idDisciplina)
);

CREATE TABLE Aluno (
    idAluno         INT           NOT NULL IDENTITY(1,1),
    nome            VARCHAR(100)  NOT NULL,
    cpf             CHAR(11)      NOT NULL,
    email           VARCHAR(100)  NOT NULL,
    dataNascimento  DATE          NOT NULL,
    cidade          VARCHAR(60)   NOT NULL,
 
    CONSTRAINT pk_Aluno         PRIMARY KEY (idAluno),
    CONSTRAINT u_cpfAluno       UNIQUE      (cpf),
    CONSTRAINT u_emailAluno     UNIQUE      (email),
    CONSTRAINT df_cidade        DEFAULT 'Cubatão' FOR cidade,
    CONSTRAINT ck_cidade        CHECK (cidade IN (
                                    'Cubatão','Santos','São Vicente','Guarujá',
                                    'Praia Grande','Bertioga','Mongaguá',
                                    'Itanhaém','Peruíbe'
                                )),
    CONSTRAINT ck_dataNascimento CHECK (DATEDIFF(YEAR, dataNascimento, GETDATE()) >= 14)
);

CREATE TABLE Matricula (
    idMatricula   INT           NOT NULL IDENTITY(1,1),
    idAluno       INT           NOT NULL,
    idTurma       INT           NOT NULL,
    dataMatricula DATE          NOT NULL,
    situacao      VARCHAR(20)   NOT NULL,
 
    CONSTRAINT pk_Matricula           PRIMARY KEY (idMatricula),
    CONSTRAINT fk_Matricula_Aluno     FOREIGN KEY (idAluno)  REFERENCES Aluno(idAluno),
    CONSTRAINT fk_Matricula_Turma     FOREIGN KEY (idTurma)  REFERENCES Turma(idTurma),
    CONSTRAINT u_alunoTurma           UNIQUE      (idAluno, idTurma),
    CONSTRAINT ck_situacao            CHECK       (situacao IN ('Ativa','Trancada','Concluída','Cancelada'))
);

CREATE TRIGGER trg_matriculaCursoUnico
ON Matricula
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Turma t1 ON t1.idTurma = i.idTurma
        JOIN Matricula m ON m.idAluno = i.idAluno AND m.idMatricula <> i.idMatricula
        JOIN Turma t2   ON t2.idTurma = m.idTurma
        WHERE t1.idCurso = t2.idCurso
    )
    BEGIN
        RAISERROR('Aluno já possui matrícula ativa em turma deste curso.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;

INSERT INTO TipoCurso (nomeTipo) VALUES
('Técnico Integrado ao Ensino Médio'),
('Técnico Subsequente'),
('Tecnológico'),
('Bacharelado'),
('Licenciatura'),
('Pós-Graduação Lato Sensu'),
('Pós-Graduação Stricto Sensu');

INSERT INTO Curso (nomeCurso, sigla, idTipoCurso) VALUES
-- Técnicos Integrados
('Técnico em Informática Integrado',                'CTII',  1),
('Técnico em Eletroeletrônica Integrado',           'CTIE',  1),
('Técnico em Administração Integrado',              'CTIA',  1),
('Técnico em Química Integrado',                    'CTIQ',  1),
('Técnico em Edificações Integrado',                'CTIED', 1),
-- Técnicos Subsequentes
('Técnico em Informática',                          'TI',    2),
('Técnico em Eletroeletrônica',                     'TEE',   2),
('Técnico em Administração',                        'TAD',   2),
('Técnico em Logística',                            'TLOG',  2),
('Técnico em Química',                              'TQ',    2),
-- Tecnológicos
('Análise e Desenvolvimento de Sistemas',           'ADS',   3),
('Gestão da Produção Industrial',                   'GPI',   3),
-- Bacharelado
('Engenharia de Controle e Automação',              'ECA',   4),
-- Pós-Graduação
('Especialização em Gestão Pública',                'PGP',   6),
('Especialização em Docência para a Ed. Profissional','PDEP',6);

INSERT INTO Professor (nome, email, titulacao) VALUES
('Ana Paula Ferreira',     'ana.ferreira@ifsp.edu.br',     'Doutora'),
('Bruno Henrique Souza',   'bruno.souza@ifsp.edu.br',      'Mestre'),
('Carlos Eduardo Lima',    'carlos.lima@ifsp.edu.br',      'Doutor'),
('Daniela Rocha Martins',  'daniela.martins@ifsp.edu.br',  'Mestra'),
('Eduardo Costa Silva',    'eduardo.silva@ifsp.edu.br',    'Especialista'),
('Fernanda Alves Pereira', 'fernanda.pereira@ifsp.edu.br', 'Doutora'),
('Gustavo Melo Ribeiro',   'gustavo.ribeiro@ifsp.edu.br',  'Mestre'),
('Helena Oliveira Santos', 'helena.santos@ifsp.edu.br',    'Mestra'),
('Igor Carvalho Nunes',    'igor.nunes@ifsp.edu.br',       'Doutor'),
('Juliana Teixeira Barros','juliana.barros@ifsp.edu.br',   'Especialista'),
('Klaus Andrade Moreira',  'klaus.moreira@ifsp.edu.br',    'Mestre'),
('Letícia Pinto Gomes',    'leticia.gomes@ifsp.edu.br',    'Doutora');

DECLARE @idADS INT = (SELECT idCurso FROM Curso WHERE sigla = 'ADS');
 
INSERT INTO Disciplina (nomeDisciplina, cargaHoraria, idCurso, idProfessor) VALUES
-- 1º Semestre
('Algoritmos e Lógica de Programação',     80, @idADS, 1),
('Fundamentos de Sistemas de Informação',  40, @idADS, 2),
('Matemática Discreta',                    80, @idADS, 3),
('Arquitetura e Organização de Computadores', 40, @idADS, 4),
('Comunicação e Expressão',                40, @idADS, 5),
-- 2º Semestre
('Programação Orientada a Objetos',        80, @idADS, 1),
('Banco de Dados I',                       80, @idADS, 9),
('Engenharia de Software',                 40, @idADS, 6),
('Redes de Computadores',                  40, @idADS, 4),
('Cálculo Aplicado',                       40, @idADS, 3),
-- 3º Semestre
('Banco de Dados II',                      80, @idADS, 9),
('Desenvolvimento Web Front-End',          80, @idADS, 7),
('Estrutura de Dados',                     80, @idADS, 1),
('Sistemas Operacionais',                  40, @idADS, 4),
('Estatística Aplicada',                   40, @idADS, 3),
-- 4º Semestre
('Desenvolvimento Web Back-End',           80, @idADS, 7),
('Análise e Projeto de Sistemas',          80, @idADS, 6),
('Segurança da Informação',                40, @idADS, 9),
('Programação Mobile',                     80, @idADS, 8),
('Empreendedorismo e Inovação',            40, @idADS, 5),
-- 5º Semestre
('Desenvolvimento de Aplicações Distribuídas', 80, @idADS, 7),
('Inteligência Artificial',                80, @idADS, 11),
('Gerência de Projetos de TI',             40, @idADS, 10),
('Interface Humano-Computador',            40, @idADS, 8),
('Tópicos Especiais em TI',                40, @idADS, 2),
-- 6º Semestre
('Trabalho de Conclusão de Curso I',       40, @idADS, 6),
('Trabalho de Conclusão de Curso II',      40, @idADS, 6),
('Estágio Supervisionado',                 160,@idADS, 10),
('Legislação em Informática',              40, @idADS, 5),
('Computação em Nuvem',                    80, @idADS, 12);

DECLARE @idADS2 INT = (SELECT idCurso FROM Curso WHERE sigla = 'ADS');
 
INSERT INTO Turma (descricao, periodo, turno, idCurso) VALUES
('ADS-2023-1', '2023/1', 'Noturno',    @idADS2),  -- 1ª turma (3º ano)
('ADS-2024-1', '2024/1', 'Noturno',    @idADS2),  -- 2ª turma (2º ano)
('ADS-2025-1', '2025/1', 'Noturno',    @idADS2);  -- 3ª turma (1º ano)

-- ============================================================
--  TurmaDisciplina – relaciona disciplinas às turmas ADS
--  Turma 1 (ADS-2023-1) → 5º e 6º semestres
--  Turma 2 (ADS-2024-1) → 3º e 4º semestres
--  Turma 3 (ADS-2025-1) → 1º e 2º semestres
-- ============================================================
DECLARE @t1 INT = (SELECT idTurma FROM Turma WHERE descricao = 'ADS-2023-1');
DECLARE @t2 INT = (SELECT idTurma FROM Turma WHERE descricao = 'ADS-2024-1');
DECLARE @t3 INT = (SELECT idTurma FROM Turma WHERE descricao = 'ADS-2025-1');

-- Turma 3 → 1º semestre (disc 1-5) + 2º semestre (disc 6-10)
INSERT INTO TurmaDisciplina (idTurma, idDisciplina) VALUES
(@t3, 1),(@t3, 2),(@t3, 3),(@t3, 4),(@t3, 5),
(@t3, 6),(@t3, 7),(@t3, 8),(@t3, 9),(@t3,10);
 
-- Turma 2 → 3º semestre (disc 11-15) + 4º semestre (disc 16-20)
INSERT INTO TurmaDisciplina (idTurma, idDisciplina) VALUES
(@t2,11),(@t2,12),(@t2,13),(@t2,14),(@t2,15),
(@t2,16),(@t2,17),(@t2,18),(@t2,19),(@t2,20);
 
-- Turma 1 → 5º semestre (disc 21-25) + 6º semestre (disc 26-30)
INSERT INTO TurmaDisciplina (idTurma, idDisciplina) VALUES
(@t1,21),(@t1,22),(@t1,23),(@t1,24),(@t1,25),
(@t1,26),(@t1,27),(@t1,28),(@t1,29),(@t1,30);

INSERT INTO Aluno (nome, cpf, email, dataNascimento, cidade) VALUES
('Abel Moreira Santos',         '00100200300', 'abel.santos@email.com',           '2005-03-12', 'Cubatão'),
('Beatriz Lima Carvalho',       '00100200301', 'beatriz.carvalho@email.com',       '2004-07-22', 'Santos'),
('Caio Ferreira Nunes',         '00100200302', 'caio.nunes@email.com',             '2003-11-05', 'São Vicente'),
('Daniela Rocha Pinto',         '00100200303', 'daniela.pinto@email.com',          '2005-01-30', 'Guarujá'),
('Eduardo Alves Costa',         '00100200304', 'eduardo.costa@email.com',          '2004-09-14', 'Praia Grande'),
('Fernanda Souza Ribeiro',      '00100200305', 'fernanda.ribeiro@email.com',       '2003-06-08', 'Cubatão'),
('Gabriel Teixeira Oliveira',   '00100200306', 'gabriel.oliveira@email.com',       '2005-04-19', 'Bertioga'),
('Helena Andrade Martins',      '00100200307', 'helena.martins@email.com',         '2004-12-01', 'Mongaguá'),
('Igor Barbosa Pereira',        '00100200308', 'igor.pereira@email.com',           '2003-08-27', 'Itanhaém'),
('Juliana Melo Gomes',          '00100200309', 'juliana.gomes@email.com',          '2005-02-15', 'Peruíbe'),
('Klaus Lopes Araújo',          '00100200310', 'klaus.araujo@email.com',           '2004-05-03', 'Cubatão'),
('Larissa Campos Vieira',       '00100200311', 'larissa.vieira@email.com',         '2003-10-11', 'Santos'),
('Marcos Dias Correia',         '00100200312', 'marcos.correia@email.com',         '2005-07-07', 'São Vicente'),
('Natália Freitas Moura',       '00100200313', 'natalia.moura@email.com',          '2004-03-25', 'Guarujá'),
('Otávio Cunha Batista',        '00100200314', 'otavio.batista@email.com',         '2003-12-19', 'Praia Grande'),
('Patrícia Ramos Fonseca',      '00100200315', 'patricia.fonseca@email.com',       '2005-09-02', 'Cubatão'),
('Rafael Mendes Azevedo',       '00100200316', 'rafael.azevedo@email.com',         '2004-01-16', 'Cubatão'),
('Sabrina Torres Castro',       '00100200317', 'sabrina.castro@email.com',         '2003-04-30', 'Santos'),
('Thiago Nascimento Silva',     '00100200318', 'thiago.silva@email.com',           '2005-06-21', 'São Vicente'),
('Ursula Cardoso Pires',        '00100200319', 'ursula.pires@email.com',           '2004-11-09', 'Guarujá'),
('Victor Paiva Rodrigues',      '00100200320', 'victor.rodrigues@email.com',       '2003-02-14', 'Praia Grande'),
('Wanessa Borges Leal',         '00100200321', 'wanessa.leal@email.com',           '2005-08-28', 'Cubatão'),
('Xênia Guimarães Nogueira',    '00100200322', 'xenia.nogueira@email.com',         '2004-04-05', 'Bertioga'),
('Yan Fontes Duarte',           '00100200323', 'yan.duarte@email.com',             '2003-07-17', 'Mongaguá'),
('Yasmin Coelho Brito',         '00100200324', 'yasmin.brito@email.com',           '2005-05-10', 'Itanhaém'),
('André Moreira Lima',          '00100200325', 'andre.lima@email.com',             '2004-10-23', 'Cubatão'),
('Bruna Santana Vasconcelos',   '00100200326', 'bruna.vasconcelos@email.com',      '2003-01-08', 'Santos'),
('César Albuquerque Farias',    '00100200327', 'cesar.farias@email.com',           '2005-11-13', 'São Vicente'),
('Diana Monteiro Lacerda',      '00100200328', 'diana.lacerda@email.com',          '2004-06-27', 'Guarujá'),
('Elias Brandão Tavares',       '00100200329', 'elias.tavares@email.com',          '2003-09-04', 'Praia Grande'),
('Flávia Rezende Amorim',       '00100200330', 'flavia.amorim@email.com',          '2005-03-18', 'Cubatão'),
('Giovanni Leite Queiroz',      '00100200331', 'giovanni.queiroz@email.com',       '2004-08-06', 'Santos'),
('Hortência Prado Macedo',      '00100200332', 'hortencia.macedo@email.com',       '2003-05-20', 'São Vicente'),
('Ivan Cavalcante Sampaio',     '00100200333', 'ivan.sampaio@email.com',           '2005-01-03', 'Cubatão'),
('Jéssica Matos Nery',          '00100200334', 'jessica.nery@email.com',           '2004-02-14', 'Guarujá'),
('Leonardo Figueiredo Cunha',   '00100200335', 'leonardo.cunha@email.com',         '2003-06-29', 'Bertioga'),
('Miriam Salles Rocha',         '00100200336', 'miriam.rocha@email.com',           '2005-10-10', 'Mongaguá'),
('Nicolas Abreu Machado',       '00100200337', 'nicolas.machado@email.com',        '2004-04-22', 'Itanhaém'),
('Olívia Espírito Santo Valim', '00100200338', 'olivia.valim@email.com',           '2003-03-07', 'Peruíbe'),
('Pedro Quirino Barreto',       '00100200339', 'pedro.barreto@email.com',          '2005-12-25', 'Cubatão'),
('Queila Rodrigues Ferraz',     '00100200340', 'queila.ferraz@email.com',          '2004-07-11', 'Santos'),
('Rodrigo Camargo Lobato',      '00100200341', 'rodrigo.lobato@email.com',         '2003-11-15', 'São Vicente'),
('Simone Pacheco Trindade',     '00100200342', 'simone.trindade@email.com',        '2005-02-28', 'Guarujá'),
('Tiago Bastos Chaves',         '00100200343', 'tiago.chaves@email.com',           '2004-09-19', 'Praia Grande'),
('Uma Girão Pimentel',          '00100200344', 'uma.pimentel@email.com',           '2003-04-01', 'Cubatão'),
('Valdo Drummond Esteves',      '00100200345', 'valdo.esteves@email.com',          '2005-08-15', 'Cubatão'),
('Wendell Nóbrega Furtado',     '00100200346', 'wendell.furtado@email.com',        '2004-05-30', 'Santos'),
('Xandra Lemos Vilela',         '00100200347', 'xandra.vilela@email.com',          '2003-10-12', 'São Vicente'),
('Yuri Magalhães Paes',         '00100200348', 'yuri.paes@email.com',              '2005-07-24', 'Guarujá'),
('Zélia Pompeu Arruda',         '00100200349', 'zelia.arruda@email.com',           '2004-03-08', 'Praia Grande'),
('Alice Braga Ventura',         '00100200350', 'alice.ventura@email.com',          '2003-08-22', 'Cubatão'),
('Bruno Cézar Wanderley',       '00100200351', 'bruno.wanderley@email.com',        '2005-04-16', 'Santos'),
('Cecília Dumont Hermes',       '00100200352', 'cecilia.hermes@email.com',         '2004-01-27', 'São Vicente'),
('Davi Evangelista Turco',      '00100200353', 'davi.turco@email.com',             '2003-06-10', 'Cubatão'),
('Eliane Castelo Godoy',        '00100200354', 'eliane.godoy@email.com',           '2005-11-04', 'Guarujá'),
('Felipe Peixoto Sena',         '00100200355', 'felipe.sena@email.com',            '2004-09-17', 'Bertioga'),
('Gabriela Coutinho Meireles',  '00100200356', 'gabriela.meireles@email.com',      '2003-03-29', 'Mongaguá'),
('Henrique Saldanha Luz',       '00100200357', 'henrique.luz@email.com',           '2005-06-13', 'Itanhaém'),
('Isabela Trombini Vianna',     '00100200358', 'isabela.vianna@email.com',         '2004-12-26', 'Peruíbe'),
('Jonas Furlan Veiga',          '00100200359', 'jonas.veiga@email.com',            '2003-07-05', 'Cubatão'),
('Karina Souto Pompeu',         '00100200360', 'karina.pompeu@email.com',          '2005-05-19', 'Santos'),
('Luciano Orsi Caputo',         '00100200361', 'luciano.caputo@email.com',         '2004-02-01', 'São Vicente'),
('Mariana Bicalho Pinto',       '00100200362', 'mariana.pinto@email.com',          '2003-10-14', 'Guarujá'),
('Newton Garrido Flores',       '00100200363', 'newton.flores@email.com',          '2005-08-28', 'Praia Grande'),
('Odete Quintão Siqueira',      '00100200364', 'odete.siqueira@email.com',         '2004-04-10', 'Cubatão'),
('Paulo Rangel Louzada',        '00100200365', 'paulo.louzada@email.com',          '2003-01-22', 'Cubatão'),
('Quitéria Meira Fontes',       '00100200366', 'quiteria.fontes@email.com',        '2005-12-06', 'Santos'),
('Roberta Couto Menezes',       '00100200367', 'roberta.menezes@email.com',        '2004-06-17', 'São Vicente'),
('Samuel Penha Bortolini',      '00100200368', 'samuel.bortolini@email.com',       '2003-09-28', 'Guarujá'),
('Talita Schimidt Branco',      '00100200369', 'talita.branco@email.com',          '2005-03-31', 'Praia Grande'),
('Ubirajara Canto Torres',      '00100200370', 'ubirajara.torres@email.com',       '2004-11-14', 'Cubatão'),
('Valéria Jardim Maciel',       '00100200371', 'valeria.maciel@email.com',         '2003-05-05', 'Santos'),
('Wilson Muniz Botelho',        '00100200372', 'wilson.botelho@email.com',         '2005-09-18', 'São Vicente'),
('Xuxa Petry Valentim',         '00100200373', 'xuxa.valentim@email.com',          '2004-07-02', 'Cubatão'),
('Yara Pinheiro Abreu',         '00100200374', 'yara.abreu@email.com',             '2003-02-16', 'Guarujá'),
('Zulmira Augusto Carneiro',    '00100200375', 'zulmira.carneiro@email.com',       '2005-10-29', 'Bertioga'),
('Adão Crispim Neto',           '00100200376', 'adao.neto@email.com',              '2004-08-11', 'Mongaguá'),
('Bianca Tovar Lacerda',        '00100200377', 'bianca.lacerda@email.com',         '2003-12-24', 'Itanhaém'),
('Cristian Duda Avelar',        '00100200378', 'cristian.avelar@email.com',        '2005-04-07', 'Peruíbe'),
('Débora Resque Zago',          '00100200379', 'debora.zago@email.com',            '2004-01-20', 'Cubatão'),
('Estevão Nardi Paganini',      '00100200380', 'estevao.paganini@email.com',       '2003-06-03', 'Santos'),
('Fabíola Selmo Motta',         '00100200381', 'fabiola.motta@email.com',          '2005-11-17', 'São Vicente'),
('Gilberto Pavan Grasso',       '00100200382', 'gilberto.grasso@email.com',        '2004-03-30', 'Guarujá'),
('Heloísa Turatti Cano',        '00100200383', 'heloisa.cano@email.com',           '2003-08-12', 'Praia Grande'),
('Ian Grossi Milani',           '00100200384', 'ian.milani@email.com',             '2005-07-26', 'Cubatão'),
('Jacira Basso Quaglio',        '00100200385', 'jacira.quaglio@email.com',         '2004-05-08', 'Cubatão'),
('Kelvin Dotto Piccinin',       '00100200386', 'kelvin.piccinin@email.com',        '2003-10-21', 'Santos'),
('Luana Zorzi Vedovatto',       '00100200387', 'luana.vedovatto@email.com',        '2005-02-03', 'São Vicente'),
('Miguel Baldan Sossela',       '00100200388', 'miguel.sossela@email.com',         '2004-12-15', 'Guarujá'),
('Norma Boin Tessaro',          '00100200389', 'norma.tessaro@email.com',          '2003-04-27', 'Praia Grande'),
('Orlando Zotti Pavan',         '00100200390', 'orlando.pavan@email.com',          '2005-09-10', 'Cubatão'),
('Priscila Ceron Bertoli',      '00100200391', 'priscila.bertoli@email.com',       '2004-07-23', 'Santos'),
('Quirino Tonet Basso',         '00100200392', 'quirino.basso@email.com',          '2003-01-05', 'São Vicente'),
('Renata Vidotto Belo',         '00100200393', 'renata.belo@email.com',            '2005-06-18', 'Cubatão'),
('Sérgio Luft Polo',            '00100200394', 'sergio.polo@email.com',            '2004-04-01', 'Guarujá'),
('Tatiana Casali Gonçalves',    '00100200395', 'tatiana.goncalves@email.com',      '2003-09-14', 'Bertioga'),
('Umberto Fagotti Rech',        '00100200396', 'umberto.rech@email.com',           '2005-12-28', 'Mongaguá'),
('Vera Bono Speranza',          '00100200397', 'vera.speranza@email.com',          '2004-10-10', 'Itanhaém'),
('William Pasini Rorato',       '00100200398', 'william.rorato@email.com',         '2003-03-22', 'Peruíbe'),
('Ximena Felini Calza',         '00100200399', 'ximena.calza@email.com',           '2005-08-05', 'Cubatão'),
('Yolanda Gubert Marin',        '00100200400', 'yolanda.marin@email.com',          '2004-06-19', 'Santos');

-- ============================================================
--  MATRÍCULAS: distribuição dos 102 alunos entre as 3 turmas
--  Turma 1 (ADS-2023-1): alunos 1–34  (idAluno 1..34)
--  Turma 2 (ADS-2024-1): alunos 35–68 (idAluno 35..68)
--  Turma 3 (ADS-2025-1): alunos 69–102(idAluno 69..102)

DECLARE @turma1 INT = (SELECT idTurma FROM Turma WHERE descricao = 'ADS-2023-1');
DECLARE @turma2 INT = (SELECT idTurma FROM Turma WHERE descricao = 'ADS-2024-1');
DECLARE @turma3 INT = (SELECT idTurma FROM Turma WHERE descricao = 'ADS-2025-1');

-- Turma 1
INSERT INTO Matricula (idAluno, idTurma, dataMatricula, situacao) VALUES
(1, @turma1,'2023-02-06','Ativa'),(2,@turma1,'2023-02-06','Ativa'),
(3, @turma1,'2023-02-06','Ativa'),(4,@turma1,'2023-02-06','Ativa'),
(5, @turma1,'2023-02-06','Ativa'),(6,@turma1,'2023-02-06','Ativa'),
(7, @turma1,'2023-02-06','Ativa'),(8,@turma1,'2023-02-06','Ativa'),
(9, @turma1,'2023-02-06','Ativa'),(10,@turma1,'2023-02-06','Ativa'),
(11,@turma1,'2023-02-06','Ativa'),(12,@turma1,'2023-02-06','Ativa'),
(13,@turma1,'2023-02-06','Ativa'),(14,@turma1,'2023-02-06','Ativa'),
(15,@turma1,'2023-02-06','Ativa'),(16,@turma1,'2023-02-06','Ativa'),
(17,@turma1,'2023-02-06','Ativa'),(18,@turma1,'2023-02-06','Ativa'),
(19,@turma1,'2023-02-06','Ativa'),(20,@turma1,'2023-02-06','Ativa'),
(21,@turma1,'2023-02-06','Ativa'),(22,@turma1,'2023-02-06','Ativa'),
(23,@turma1,'2023-02-06','Ativa'),(24,@turma1,'2023-02-06','Ativa'),
(25,@turma1,'2023-02-06','Ativa'),(26,@turma1,'2023-02-06','Ativa'),
(27,@turma1,'2023-02-06','Ativa'),(28,@turma1,'2023-02-06','Ativa'),
(29,@turma1,'2023-02-06','Ativa'),(30,@turma1,'2023-02-06','Ativa'),
(31,@turma1,'2023-02-06','Ativa'),(32,@turma1,'2023-02-06','Ativa'),
(33,@turma1,'2023-02-06','Ativa'),(34,@turma1,'2023-02-06','Ativa');

-- Turma 2
INSERT INTO Matricula (idAluno, idTurma, dataMatricula, situacao) VALUES
(35,@turma2,'2024-02-05','Ativa'),(36,@turma2,'2024-02-05','Ativa'),
(37,@turma2,'2024-02-05','Ativa'),(38,@turma2,'2024-02-05','Ativa'),
(39,@turma2,'2024-02-05','Ativa'),(40,@turma2,'2024-02-05','Ativa'),
(41,@turma2,'2024-02-05','Ativa'),(42,@turma2,'2024-02-05','Ativa'),
(43,@turma2,'2024-02-05','Ativa'),(44,@turma2,'2024-02-05','Ativa'),
(45,@turma2,'2024-02-05','Ativa'),(46,@turma2,'2024-02-05','Ativa'),
(47,@turma2,'2024-02-05','Ativa'),(48,@turma2,'2024-02-05','Ativa'),
(49,@turma2,'2024-02-05','Ativa'),(50,@turma2,'2024-02-05','Ativa'),
(51,@turma2,'2024-02-05','Ativa'),(52,@turma2,'2024-02-05','Ativa'),
(53,@turma2,'2024-02-05','Ativa'),(54,@turma2,'2024-02-05','Ativa'),
(55,@turma2,'2024-02-05','Ativa'),(56,@turma2,'2024-02-05','Ativa'),
(57,@turma2,'2024-02-05','Ativa'),(58,@turma2,'2024-02-05','Ativa'),
(59,@turma2,'2024-02-05','Ativa'),(60,@turma2,'2024-02-05','Ativa'),
(61,@turma2,'2024-02-05','Ativa'),(62,@turma2,'2024-02-05','Ativa'),
(63,@turma2,'2024-02-05','Ativa'),(64,@turma2,'2024-02-05','Ativa'),
(65,@turma2,'2024-02-05','Ativa'),(66,@turma2,'2024-02-05','Ativa'),
(67,@turma2,'2024-02-05','Ativa'),(68,@turma2,'2024-02-05','Ativa');

-- Turma 3
INSERT INTO Matricula (idAluno, idTurma, dataMatricula, situacao) VALUES
(69, @turma3,'2025-02-03','Ativa'),(70, @turma3,'2025-02-03','Ativa'),
(71, @turma3,'2025-02-03','Ativa'),(72, @turma3,'2025-02-03','Ativa'),
(73, @turma3,'2025-02-03','Ativa'),(74, @turma3,'2025-02-03','Ativa'),
(75, @turma3,'2025-02-03','Ativa'),(76, @turma3,'2025-02-03','Ativa'),
(77, @turma3,'2025-02-03','Ativa'),(78, @turma3,'2025-02-03','Ativa'),
(79, @turma3,'2025-02-03','Ativa'),(80, @turma3,'2025-02-03','Ativa'),
(81, @turma3,'2025-02-03','Ativa'),(82, @turma3,'2025-02-03','Ativa'),
(83, @turma3,'2025-02-03','Ativa'),(84, @turma3,'2025-02-03','Ativa'),
(85, @turma3,'2025-02-03','Ativa'),(86, @turma3,'2025-02-03','Ativa'),
(87, @turma3,'2025-02-03','Ativa'),(88, @turma3,'2025-02-03','Ativa'),
(89, @turma3,'2025-02-03','Ativa'),(90, @turma3,'2025-02-03','Ativa'),
(91, @turma3,'2025-02-03','Ativa'),(92, @turma3,'2025-02-03','Ativa'),
(93, @turma3,'2025-02-03','Ativa'),(94, @turma3,'2025-02-03','Ativa'),
(95, @turma3,'2025-02-03','Ativa'),(96, @turma3,'2025-02-03','Ativa'),
(97, @turma3,'2025-02-03','Ativa'),(98, @turma3,'2025-02-03','Ativa'),
(99, @turma3,'2025-02-03','Ativa'),(100,@turma3,'2025-02-03','Ativa'),
(101,@turma3,'2025-02-03','Ativa'),(102,@turma3,'2025-02-03','Ativa');