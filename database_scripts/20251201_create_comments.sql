-- 決まりどおりの新しいファイル（YYYYMMDD_ で始まり、名前の順 = 当てる順）
CREATE TABLE comments (id INT AUTO_INCREMENT PRIMARY KEY, post_id INT NOT NULL, body TEXT);
