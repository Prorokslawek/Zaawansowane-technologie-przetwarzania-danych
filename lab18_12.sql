-- 1
CREATE TABLE CYTATY AS SELECT * FROM ZTPD.CYTATY;

-- 2
SELECT AUTOR, TEKST
FROM CYTATY
WHERE LOWER(TEKST) LIKE '%optymista%'
  AND LOWER(TEKST) LIKE '%pesymista%';

-- 3
CREATE INDEX CYTATY_TEKST_IDX ON CYTATY(TEKST)
INDEXTYPE IS CTXSYS.CONTEXT;

-- 4
SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'optymista AND pesymista', 1) > 0;

-- 5
SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'pesymista NOT optymista', 1) > 0;

-- 6
SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'NEAR((optymista, pesymista), 3)', 1) > 0;

-- 7
SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'NEAR((optymista, pesymista), 10)', 1) > 0;

-- 8
SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'życi%', 1) > 0;

-- 9
SELECT AUTOR, TEKST, SCORE(1) AS DOPASOWANIE
FROM CYTATY
WHERE CONTAINS(TEKST, 'życi%', 1) > 0;

-- 10
SELECT AUTOR, TEKST, SCORE(1) AS DOPASOWANIE
FROM CYTATY
WHERE CONTAINS(TEKST, 'życi%', 1) > 0
ORDER BY SCORE(1) DESC
FETCH FIRST 1 ROWS ONLY;

-- 11
SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'fuzzy(probelm)', 1) > 0;

-- 12
INSERT INTO CYTATY VALUES (
    (SELECT MAX(ID) + 1 FROM CYTATY),
    'Bertrand Russell',
    'To smutne, że głupcy są tacy pewni siebie, a ludzie rozsądni tacy pełni wątpliwości.'
);
COMMIT;

-- 13
-- Zapytanie nie zwraca wyników, ponieważ indeks pełnotekstowy typu CONTEXT
-- przy domyślnych preferencjach nie synchronizuje się automatycznie przy operacjach DML.
SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'głupcy', 1) > 0;

-- 14
SELECT TOKEN_TEXT
FROM DR$CYTATY_TEKST_IDX$I;

SELECT TOKEN_TEXT
FROM DR$CYTATY_TEKST_IDX$I
WHERE TOKEN_TEXT = 'GŁUPCY';

-- 15
DROP INDEX CYTATY_TEKST_IDX;

CREATE INDEX CYTATY_TEKST_IDX ON CYTATY(TEKST)
INDEXTYPE IS CTXSYS.CONTEXT;

-- 16
SELECT TOKEN_TEXT
FROM DR$CYTATY_TEKST_IDX$I
WHERE TOKEN_TEXT = 'GŁUPCY';

SELECT AUTOR, TEKST
FROM CYTATY
WHERE CONTAINS(TEKST, 'głupcy', 1) > 0;

-- 17
DROP INDEX CYTATY_TEKST_IDX;
DROP TABLE CYTATY;

-- Zaawansowane indeksowanie i wyszukiwanie

-- 1
CREATE TABLE QUOTES AS SELECT * FROM ZTPD.QUOTES;

-- 2
CREATE INDEX QUOTES_TEXT_IDX ON QUOTES(TEXT)
INDEXTYPE IS CTXSYS.CONTEXT;

-- 3
SELECT AUTHOR, TEXT FROM QUOTES WHERE CONTAINS(TEXT, 'work', 1) > 0;
SELECT AUTHOR, TEXT FROM QUOTES WHERE CONTAINS(TEXT, '$work', 1) > 0;
SELECT AUTHOR, TEXT FROM QUOTES WHERE CONTAINS(TEXT, 'working', 1) > 0;
SELECT AUTHOR, TEXT FROM QUOTES WHERE CONTAINS(TEXT, '$working', 1) > 0;

-- 4
-- System nie zwrócił wyników, ponieważ słowo 'it' znajduje się na domyślnej liście
-- słów pomijanych (DEFAULT_STOPLIST) i nie zostało zaindeksowane.
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, 'it', 1) > 0;

-- 5
SELECT * FROM CTX_STOPLISTS;

-- 6
SELECT *
FROM CTX_STOPWORDS
WHERE SPW_STOPLIST = 'DEFAULT_STOPLIST';

-- 7
DROP INDEX QUOTES_TEXT_IDX;

CREATE INDEX QUOTES_TEXT_IDX ON QUOTES(TEXT)
INDEXTYPE IS CTXSYS.CONTEXT
PARAMETERS ('stoplist CTXSYS.EMPTY_STOPLIST');

-- 8
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, 'it', 1) > 0;

-- 9
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, 'fool AND humans', 1) > 0;

-- 10
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, 'fool AND computer', 1) > 0;

-- 11
-- Pojawia się błąd DRG-10837: sekcja SENTENCE nie istnieje, ponieważ domyślna grupa sekcji
-- nie definiuje granic zdań (SENTENCE) ani akapitów (PARAGRAPH).
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, '(fool AND humans) WITHIN SENTENCE', 1) > 0;

-- 12
DROP INDEX QUOTES_TEXT_IDX;

-- 13
BEGIN
    CTX_DDL.CREATE_SECTION_GROUP('nullgroup', 'NULL_SECTION_GROUP');
    CTX_DDL.ADD_SPECIAL_SECTION('nullgroup', 'SENTENCE');
    CTX_DDL.ADD_SPECIAL_SECTION('nullgroup', 'PARAGRAPH');
END;
/

-- 14
CREATE INDEX QUOTES_TEXT_IDX ON QUOTES(TEXT)
INDEXTYPE IS CTXSYS.CONTEXT
PARAMETERS ('stoplist CTXSYS.EMPTY_STOPLIST section group nullgroup');

-- 15
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, '(fool AND humans) WITHIN SENTENCE', 1) > 0;

SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, '(fool AND computer) WITHIN SENTENCE', 1) > 0;

-- 16
-- Tak, zwrócił również cytaty z 'non-humans', ponieważ domyślny lekser traktuje myślnik '-'
-- jako znak interpunkcyjny (separator słów), rozbijając 'non-humans' na osobne tokeny 'non' i 'humans'.
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, 'humans', 1) > 0;

-- 17
DROP INDEX QUOTES_TEXT_IDX;

BEGIN
    CTX_DDL.CREATE_PREFERENCE('lex_z_m', 'BASIC_LEXER');
    CTX_DDL.SET_ATTRIBUTE('lex_z_m', 'printjoins', '-');
    CTX_DDL.SET_ATTRIBUTE('lex_z_m', 'index_text', 'YES');
END;
/

CREATE INDEX QUOTES_TEXT_IDX ON QUOTES(TEXT)
INDEXTYPE IS CTXSYS.CONTEXT
PARAMETERS ('stoplist CTXSYS.EMPTY_STOPLIST section group nullgroup lexer lex_z_m');

-- 18
-- Nie, tym razem system nie zwrócił cytatów z 'non-humans' (zostało ono zaindeksowane jako jeden osobny wyraz).
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, 'humans', 1) > 0;

-- 19
SELECT AUTHOR, TEXT
FROM QUOTES
WHERE CONTAINS(TEXT, 'non\-humans', 1) > 0;

-- 20
DROP TABLE QUOTES;

BEGIN
    CTX_DDL.DROP_PREFERENCE('lex_z_m');
    CTX_DDL.DROP_SECTION_GROUP('nullgroup');
END;
/