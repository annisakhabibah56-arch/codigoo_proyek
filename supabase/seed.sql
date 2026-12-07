-- Run AFTER schema.sql. Seeds the 5 modules, 1 pre test and 2 post tests (HOTS).

insert into materials (id, position, code, title, topics, video_url, content) values
('10000000-0000-0000-0000-000000000001', 1, 'Modul 01', 'Logika Pemrograman & Algoritma',
 'Pemikiran komputasional (Dekomposisi, Pengenalan Pola, Abstraksi, Perancangan Algoritma), Flowchart & Pseudocode, Variabel, Alokasi Memori RAM, dan Operator',
 'https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT',
$c$# 1. Computational Thinking
Computational thinking is a way of solving problems so that a person or a computer can carry out the solution. It has four pillars:
- **Decomposition**: break a big problem into small parts. An online shop becomes login, product list, cart, and payment.
- **Pattern Recognition**: find similarities and repeated structures, so one solution can be reused. Every form needs validation.
- **Abstraction**: keep only the details that matter and ignore the rest. A map app shows roads, not every tree.
- **Algorithm Design**: write clear, ordered steps that solve the problem.
# 2. Algorithms, Flowcharts and Pseudocode
An algorithm is a finite list of unambiguous steps that produces a result. We can show it visually as a **flowchart** or as text called **pseudocode**.
Flowchart symbols:
- **Terminator (oval)**: Start or End.
- **Input/Output (parallelogram)**: read data or show a result.
- **Process (rectangle)**: do a calculation or an action.
- **Decision (diamond)**: test a condition with a Yes/No branch.
- **Flow line (arrow)**: shows the order of the steps.
Pseudocode example:
```
START
  INPUT score
  IF score >= 75 THEN
    PRINT "Pass"
  ELSE
    PRINT "Remedial"
  END IF
END
```
# 3. Variables and RAM Memory Allocation
A variable is a named place in RAM that stores a value. When the program runs, the operating system reserves memory for each variable. The data type decides how much memory is needed and how the bits are read.
```
int age = 16;         // whole number (4 bytes)
double price = 12.5;  // decimal number (8 bytes)
String name = "Rina"; // text, stored as a sequence of characters
```
Local variables usually live on the **stack** (fast, cleaned automatically). Objects and large data live on the **heap**.
# 4. Operators
- **Arithmetic**: + - * / %
- **Comparison**: == != > < >= <=
- **Logical**: && (AND), || (OR), ! (NOT)
- **Assignment**: = += -= *=
Operator precedence: multiplication and division run before addition and subtraction. Use parentheses to be clear.
```
int a = 7, b = 2;
a / b;               // 3 (integer division)
a % b;               // 1 (remainder)
(a > b) && (b > 0);  // true
```$c$),

('10000000-0000-0000-0000-000000000002', 2, 'Modul 02', 'Pemrograman Berbasis Objek (OOP)',
 'Konsep Class & Object, Encapsulation & Access Modifier, Inheritance (Pewarisan), Polymorphism, dan Abstraction',
 'https://youtu.be/1PjHsUnOkes?si=vVCww69PMg2X7mSC',
$c$# 1. Class and Object
A **class** is a blueprint. An **object** is a real instance created from that blueprint. A class defines **attributes** (data) and **methods** (behavior).
```
class Student {
  String name;
  int score;
  void study() { print("$name is studying"); }
}
Student rina = Student();  // an object
```
# 2. Encapsulation and Access Modifiers
Encapsulation bundles data and the methods that work on it, and protects the data from invalid changes. Access modifiers control who can use a member:
- **public**: accessible from anywhere.
- **private**: accessible only inside the class.
- **protected**: accessible in the class and its subclasses.
```
class Account {
  private double balance = 0;
  void deposit(double amount) {
    if (amount > 0) balance += amount;
  }
  double getBalance() { return balance; }
}
```
# 3. Inheritance
A subclass reuses the attributes and methods of a superclass. This removes duplicated code and models an "is-a" relationship: a Dog is an Animal.
```
class Animal { String name; void eat() {} void speak() {} }
class Dog extends Animal { void speak() { print("Woof"); } }
```
# 4. Polymorphism
The same method call behaves differently depending on the object. Overriding speak() in Dog and Cat means a list of Animals can all call speak() and each answers in its own way.
# 5. Abstraction
Abstraction shows what an object does and hides how it does it. Abstract classes and interfaces define a contract that subclasses must follow. Drivers use a steering wheel without knowing how the engine works.$c$),

('10000000-0000-0000-0000-000000000003', 3, 'Modul 03', 'Basis Data Relasional & SQL',
 'Pengelolaan RDBMS, Primary Key, Foreign Key, Relasi Tabel, serta Query SQL (DDL, DML, dan JOIN)',
 'https://youtu.be/V02WnfI1PnM?si=HPKwMAXV9x-g7TgA',
$c$# 1. RDBMS
A relational database management system (RDBMS) such as MySQL or PostgreSQL stores data in **tables** made of **rows** (records) and **columns** (attributes). It manages users, security, transactions, and backups.
# 2. Keys and Relationships
- **Primary Key (PK)**: a column that uniquely identifies each row. It cannot be NULL or duplicated.
- **Foreign Key (FK)**: a column that points to the primary key of another table and keeps data consistent.
Relationship types: one-to-one, **one-to-many** (one customer, many orders), and many-to-many (students and courses, solved with a junction table).
# 3. DDL - Data Definition Language
DDL defines the structure of the database.
```
CREATE TABLE students (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);
ALTER TABLE students ADD email VARCHAR(100);
DROP TABLE old_table;
```
# 4. DML - Data Manipulation Language
DML works with the data inside the tables.
```
INSERT INTO students (id, name) VALUES (1, 'Rina');
SELECT * FROM students WHERE name = 'Rina';
UPDATE students SET name = 'Rina A.' WHERE id = 1;
DELETE FROM students WHERE id = 1;
```
Always use WHERE with UPDATE and DELETE.
# 5. JOIN
JOIN combines rows from two tables using a related column.
- **INNER JOIN**: only rows that match in both tables.
- **LEFT JOIN**: all rows from the left table, plus matches from the right.
```
SELECT s.name, e.course
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.id;
```$c$),

('10000000-0000-0000-0000-000000000004', 4, 'Modul 04', 'Pemrograman Web Front-End',
 'Anatomi Web: struktur HTML5 semantik, CSS3 styling & layout responsif, manipulasi DOM JavaScript ES6+, dan event listener',
 'https://youtu.be/RUTV_5m4VeI?si=-VHSP1JR0BofOTmC',
$c$# 1. Semantic HTML5
HTML gives a page its structure. Semantic elements describe meaning, which helps accessibility and SEO: header, nav, main, section, article, aside, footer.
```
<body>
  <header><h1>My Blog</h1></header>
  <nav>...</nav>
  <main><article>...</article></main>
  <footer>...</footer>
</body>
```
# 2. CSS3 Styling and Responsive Layout
CSS controls colors, spacing, and layout. Use **Flexbox** for one-dimensional layouts and **Grid** for two-dimensional layouts. **Media queries** adapt the layout to the screen size.
```
.cards { display: flex; flex-wrap: wrap; gap: 16px; }
@media (max-width: 600px) {
  .cards { flex-direction: column; }
}
```
# 3. JavaScript ES6+ and the DOM
The DOM is a tree of objects that represents the page. JavaScript can read and change it. Modern syntax includes let/const, arrow functions, template literals, and destructuring.
```
const title = document.querySelector("h1");
title.textContent = `Hello, ${name}!`;
```
# 4. Event Listeners
Event listeners run code when something happens, such as a click or a key press.
```
const btn = document.getElementById("btn");
btn.addEventListener("click", () => {
  alert("Clicked!");
});
```
Load your script with defer, or place it at the end of body, so the elements exist when the code runs.$c$),

('10000000-0000-0000-0000-000000000005', 5, 'Modul 05', 'Pengembangan Web Back-End & API',
 'Arsitektur Client-Server, metode HTTP (GET, POST, PUT, DELETE), RESTful API, format JSON, dan autentikasi token JWT',
 'https://youtu.be/vQJJ_K1JbEA?si=dB_Lj0KViN_-vRrR',
$c$# 1. Client-Server Architecture
The **client** (browser or mobile app) sends a **request**. The **server** processes it, may talk to a **database**, and returns a **response**. The two sides communicate over HTTP.
# 2. HTTP Methods
- **GET**: read data (safe, no changes).
- **POST**: create new data.
- **PUT**: replace or update existing data.
- **DELETE**: remove data.
Common status codes: 200 OK, 201 Created, 400 Bad Request, 401 Unauthorized, 404 Not Found, 500 Server Error.
# 3. RESTful API
REST organizes an API around **resources** and uses HTTP methods as actions.
```
GET    /users      -> list users
GET    /users/5    -> get user 5
POST   /users      -> create a user
PUT    /users/5    -> update user 5
DELETE /users/5    -> delete user 5
```
# 4. JSON
JSON is a lightweight, readable data format used by most APIs.
```
{
  "id": 5,
  "name": "Rina",
  "skills": ["HTML", "SQL"]
}
```
# 5. JWT Authentication
After login the server returns a **JSON Web Token**. The client sends it in the Authorization header on every request. A JWT has three parts: header.payload.signature. The signature is created with a secret key, so the server can detect any change to the payload.
```
Authorization: Bearer eyJhbGciOi...
```
Never store passwords inside a token and always use HTTPS.$c$)
on conflict (id) do nothing;

insert into tests (id, kind, title, description) values
('20000000-0000-0000-0000-0000000000a1', 'pre',  'Pre Test — Semua Materi', '5 soal untuk mengukur pemahaman awal dari seluruh materi RPL.'),
('20000000-0000-0000-0000-0000000000a2', 'post', 'Post Test 1 — HOTS', '5 soal HOTS untuk menerapkan dan menganalisis konsep RPL.'),
('20000000-0000-0000-0000-0000000000a3', 'post', 'Post Test 2 — HOTS', '5 soal HOTS lanjutan untuk mengevaluasi pemecahan masalah RPL.')
on conflict (id) do nothing;

-- PRE TEST
insert into questions (test_id, module_id, position, prompt, options, correct_index, explanation, level) values
('20000000-0000-0000-0000-0000000000a1','10000000-0000-0000-0000-000000000001',1,
 'Which computational thinking pillar means ignoring unimportant details and focusing only on what matters for the problem?',
 array['Decomposition','Pattern Recognition','Abstraction','Algorithm Design'],2,
 'Abstraction removes irrelevant details so you can focus on the essentials.','LOTS'),
('20000000-0000-0000-0000-0000000000a1','10000000-0000-0000-0000-000000000002',2,
 'Which OOP principle hides the internal data of an object and allows access only through methods?',
 array['Inheritance','Encapsulation','Polymorphism','Compilation'],1,
 'Encapsulation protects data with access modifiers and exposes it through methods.','LOTS'),
('20000000-0000-0000-0000-0000000000a1','10000000-0000-0000-0000-000000000003',3,
 'Which key uniquely identifies every row in a table?',
 array['Primary Key','Foreign Key','Alias Key','Backup Key'],0,
 'A primary key is unique and not null for every row.','LOTS'),
('20000000-0000-0000-0000-0000000000a1','10000000-0000-0000-0000-000000000004',4,
 'Which HTML5 element is a semantic element for self-contained content such as a blog post?',
 array['<div>','<span>','<article>','<b>'],2,
 '<article> describes independent, self-contained content.','LOTS'),
('20000000-0000-0000-0000-0000000000a1','10000000-0000-0000-0000-000000000005',5,
 'Which HTTP method is normally used to create a new resource in a REST API?',
 array['GET','DELETE','PUT','POST'],3,
 'POST creates a new resource; PUT updates or replaces one.','LOTS');

-- POST TEST 1 (HOTS)
insert into questions (test_id, module_id, position, prompt, options, correct_index, explanation, level) values
('20000000-0000-0000-0000-0000000000a2','10000000-0000-0000-0000-000000000001',1,
 'A student writes: avg = a + b + c / 3 to compute the average of three scores. With a = 90, b = 60 and c = 30, what happens and how should it be fixed?',
 array['It returns 60 because operators run from left to right; no fix is needed',
       'It returns 160 because division runs before addition; fix it with avg = (a + b + c) / 3',
       'It returns 180 because / is ignored; fix it with avg = a + b + c * 3',
       'It returns 30 because only the last variable is used; declare avg first'],1,
 'Division has higher precedence: 30 / 3 = 10, then 90 + 60 + 10 = 160. Parentheses give (90 + 60 + 30) / 3 = 60.','HOTS'),
('20000000-0000-0000-0000-0000000000a2','10000000-0000-0000-0000-000000000002',2,
 'A BankAccount class has a public field balance, and another developer sets account.balance = -500000. Which redesign best prevents invalid states while still allowing deposits?',
 array['Keep balance public and add a comment asking developers to be careful',
       'Copy the balance into a second public field as a backup',
       'Make balance private and provide deposit(amount) and getBalance() methods that validate every change',
       'Convert the class into a function so it has no fields'],2,
 'Encapsulation: private data plus validating methods keeps the object in a valid state.','HOTS'),
('20000000-0000-0000-0000-0000000000a2','10000000-0000-0000-0000-000000000003',3,
 'Tables: Students(id PK, name) and Enrollments(id PK, student_id FK, course). You need a list of ALL students, including those who have no enrollment yet. Which query is correct?',
 array['SELECT s.name, e.course FROM Students s INNER JOIN Enrollments e ON e.student_id = s.id;',
       'SELECT s.name, e.course FROM Students s LEFT JOIN Enrollments e ON e.student_id = s.id;',
       'SELECT s.name, e.course FROM Enrollments e RIGHT JOIN Students s ON e.id = s.id;',
       'SELECT name, course FROM Students, Enrollments WHERE Students.id <> Enrollments.id;'],1,
 'LEFT JOIN keeps every row of the left table (Students), even without a match.','HOTS'),
('20000000-0000-0000-0000-0000000000a2','10000000-0000-0000-0000-000000000004',4,
 'A page has a script in <head> that calls document.getElementById("btn").addEventListener("click", show). The button is in <body>. Clicking does nothing and the console says the element is null. What is the most likely cause and the best fix?',
 array['CSS is blocking JavaScript; remove the stylesheet',
       'addEventListener cannot be used on buttons; use onclick in HTML only',
       'The page must be reloaded twice for events to work',
       'The script runs before the button exists in the DOM; add defer or move the script to the end of <body>'],3,
 'The DOM is not built yet when the script runs, so the element is null.','HOTS'),
('20000000-0000-0000-0000-0000000000a2','10000000-0000-0000-0000-000000000005',5,
 'A developer deletes a user with GET /deleteUser?id=5. Why is this poor REST design and what is the better approach?',
 array['GET must be read-only and repeatable, so crawlers or prefetching could delete data; use DELETE /users/5 with authentication',
       'GET is too slow for deletions; use POST /deleteUser instead',
       'GET cannot carry an id; send the id in the response body instead',
       'There is no problem; any method may be used for deletion'],0,
 'GET is a safe method. Destructive actions belong to DELETE and need authentication.','HOTS');

-- POST TEST 2 (HOTS)
insert into questions (test_id, module_id, position, prompt, options, correct_index, explanation, level) values
('20000000-0000-0000-0000-0000000000a3','10000000-0000-0000-0000-000000000001',1,
 'You must design a school library app. Which approach best applies computational thinking?',
 array['Write everything in one long script and split it later if it gets slow',
       'Start by choosing colors and fonts for every screen',
       'Split it into Members, Books, Borrowing and Fines, then design an algorithm for each part',
       'Copy an existing app and change its name'],2,
 'Decomposition breaks a large problem into manageable parts that can each get an algorithm.','HOTS'),
('20000000-0000-0000-0000-0000000000a3','10000000-0000-0000-0000-000000000002',2,
 'Dog and Cat both need name and eat(), but each makes a different sound. Which design avoids duplicate code and supports different behavior?',
 array['Create an Animal superclass with name and eat(); Dog and Cat inherit it and override speak()',
       'Copy name and eat() into both classes separately',
       'Use one Pet class with an if statement for every animal type',
       'Make all fields global variables'],0,
 'Inheritance shares common code; overriding speak() gives polymorphic behavior.','HOTS'),
('20000000-0000-0000-0000-0000000000a3','10000000-0000-0000-0000-000000000003',3,
 'An Orders table repeats customer_name and customer_phone on every order, so changing a phone number means editing many rows. What is the best improvement?',
 array['Add more columns for old phone numbers',
       'Delete the customer_phone column',
       'Store everything in a single text column',
       'Create a Customers table with a primary key and keep only customer_id as a foreign key in Orders'],3,
 'Separating customers into their own table removes redundancy; Orders references them by foreign key.','HOTS'),
('20000000-0000-0000-0000-0000000000a3','10000000-0000-0000-0000-000000000004',4,
 'A card layout overflows on small phone screens. Which approach is best?',
 array['Use fixed pixel widths for every card',
       'Use flexbox or grid with flex-wrap and a media query such as @media (max-width: 600px) to stack the cards',
       'Hide the cards on phones',
       'Use a bigger font so the cards fill the screen'],1,
 'Responsive layout combines flexible containers with media queries.','HOTS'),
('20000000-0000-0000-0000-0000000000a3','10000000-0000-0000-0000-000000000005',5,
 'A user edits the payload of a JWT to role: admin and sends it to the server. Why will a correct server reject it?',
 array['JWTs cannot contain a role',
       'The server only accepts tokens issued in the last second',
       'The signature no longer matches the modified header and payload, so verification fails',
       'The token is encrypted so it cannot be edited'],2,
 'The signature is made with the server secret; any change to the payload breaks it.','HOTS');

insert into projects (id, title, description, due_date, max_score) values
('40000000-0000-0000-0000-000000000001', 'Project 01 — Personal Portfolio', 'Buat website portofolio responsif dengan HTML semantik, CSS, dan JavaScript. Kumpulkan tautan repository GitHub atau website yang sudah di-deploy.', current_date + 14, 100),
('40000000-0000-0000-0000-000000000004', 'Project 02 — REST API', 'Rancang REST API sederhana untuk data buku dengan endpoint GET, POST, PUT, dan DELETE. Sertakan contoh request/response JSON dan dokumentasi endpoint.', current_date + 21, 100),
('40000000-0000-0000-0000-000000000005', 'Project 03 — Database Perpustakaan', 'Buat rancangan database perpustakaan dengan tabel buku, anggota, dan peminjaman. Tentukan PK/FK dan tuliskan query JOIN untuk laporan peminjaman.', current_date + 28, 100),
('40000000-0000-0000-0000-000000000006', 'Project 04 — OOP Mini App', 'Buat aplikasi pengelolaan tugas menggunakan class, object, encapsulation, inheritance, dan polymorphism. Sertakan README dan tangkapan layar hasil.', current_date + 35, 100),
('40000000-0000-0000-0000-000000000007', 'Project 05 — Debugging Challenge', 'Pilih sebuah program yang memiliki minimal tiga bug, jelaskan penyebabnya, perbaiki, dan kumpulkan kode serta catatan pengujian sebelum/sesudah.', current_date + 42, 100)
on conflict do nothing;


-- Ensure the intended catalogue is applied when this seed is rerun on an existing database.
update materials set code='Modul 01', title='Logika Pemrograman & Algoritma',
  topics='Pemikiran komputasional (Dekomposisi, Pengenalan Pola, Abstraksi, Perancangan Algoritma), representasi Flowchart & Pseudocode, Variabel, Alokasi Memori RAM, dan Operator',
  video_url='https://youtu.be/60K7zxIjHQo?si=Hd4q3Te42XjmGzyT'
where id='10000000-0000-0000-0000-000000000001';
update materials set code='Modul 02', title='Pemrograman Berbasis Objek (OOP)',
  topics='Konsep Class & Object, Encapsulation & Access Modifier, Inheritance (Pewarisan), Polymorphism, dan Abstraction',
  video_url='https://youtu.be/1PjHsUnOkes?si=vVCww69PMg2X7mSC'
where id='10000000-0000-0000-0000-000000000002';
update materials set code='Modul 03', title='Basis Data Relasional & SQL',
  topics='Pengelolaan RDBMS, Primary Key, Foreign Key, Relasi Tabel, serta Query SQL (DDL, DML, dan JOIN)',
  video_url='https://youtu.be/V02WnfI1PnM?si=HPKwMAXV9x-g7TgA'
where id='10000000-0000-0000-0000-000000000003';
update materials set code='Modul 04', title='Pemrograman Web Front-End',
  topics='Anatomi Web: struktur HTML5 semantik, CSS3 styling & layout responsif, manipulasi DOM JavaScript ES6+, dan event listener',
  video_url='https://youtu.be/RUTV_5m4VeI?si=-VHSP1JR0BofOTmC'
where id='10000000-0000-0000-0000-000000000004';
update materials set code='Modul 05', title='Pengembangan Web Back-End & API',
  topics='Arsitektur Client-Server, metode HTTP (GET, POST, PUT, DELETE), RESTful API, format JSON, dan autentikasi token JWT',
  video_url='https://youtu.be/vQJJ_K1JbEA?si=dB_Lj0KViN_-vRrR'
where id='10000000-0000-0000-0000-000000000005';
