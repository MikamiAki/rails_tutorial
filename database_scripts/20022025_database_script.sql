-- 日・月・年の順の日付（2025-02-20）。名前の順では先頭に来てしまう
ALTER TABLE posts ADD COLUMN title VARCHAR(100) NULL;
