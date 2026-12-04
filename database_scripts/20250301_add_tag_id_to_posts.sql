-- 同じ日付。名前の順では create_tags より先に来るが、tags の後に当てる必要がある
ALTER TABLE posts ADD COLUMN tag_id INT NULL, ADD CONSTRAINT fk_posts_tag FOREIGN KEY (tag_id) REFERENCES tags(id);
