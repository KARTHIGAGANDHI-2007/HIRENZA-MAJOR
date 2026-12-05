-- CuriousFreaks sample data (generated from the same content the backend seeds automatically).
-- Run AFTER schema.sql. Demo user accounts are created by the backend on first start (BCrypt hashes cannot be pre-written here).
USE curiousfreaks;
SET NAMES utf8mb4;

INSERT IGNORE INTO achievements (code,name,description,icon) VALUES
('FIRST_QUIZ','First Quiz','Complete your first quiz','🎯'),
('QUIZ_10','Quiz Master','Complete 10 quizzes','🏅'),
('PERFECT_SCORE','Perfect Score','Score 100% in a quiz','💯'),
('TOPICS_10','Curious Mind','Complete 10 topics','📚'),
('FIRST_CODE','First Accepted Code','Get your first accepted coding submission','💻'),
('CODE_5','Code Warrior','Get 5 accepted coding submissions','⚔️'),
('NOTE_TAKER','Note Taker','Save your first study note','📝'),
('STREAK_3','On Fire','Reach a 3-day learning streak','🔥'),
('STREAK_7','Unstoppable','Reach a 7-day learning streak','🚀'),
('XP_500','Rising Star','Earn 500 XP','⭐');

INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('java','Java Programming','Learn Java from first program to OOP, collections, exceptions, files and JDBC.','☕','Programming',1);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('python','Python Programming','Python from basics to functions, data structures and object-oriented programming.','🐍','Programming',2);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('c-programming','C Programming','Foundations of programming with C: control flow, arrays, pointers and memory.','🔧','Programming',3);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('cpp','C++ Programming','C++ with classes, references, STL containers and templates.','⚙️','Programming',4);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('dsa','Data Structures and Algorithms','Core data structures and algorithms with complexity, for coding rounds and interviews.','🧠','Programming',5);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('aptitude','Quantitative Aptitude','Formulas, shortcuts and practice for the quantitative section of placement tests.','🔢','Aptitude',6);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('logical-reasoning','Logical Reasoning','Series, coding, relations, directions, puzzles and other reasoning patterns.','🧩','Aptitude',7);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('verbal-ability','Verbal Ability','Grammar, vocabulary, comprehension and sentence skills for the English section.','📖','Aptitude',8);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('sql-dbms','SQL and DBMS','Relational databases, SQL commands, joins, normalization and transactions.','🗄️','Core CS',9);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('operating-systems','Operating Systems','Processes, scheduling, synchronization, deadlocks and memory management.','💽','Core CS',10);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('computer-networks','Computer Networks','OSI and TCP/IP models, IP addressing, protocols and network security basics.','🌐','Core CS',11);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('software-engineering','Software Engineering','SDLC models, requirements, design, version control and project management.','🛠️','Core CS',12);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('software-testing','Software Testing','Testing fundamentals, test design techniques, defect life cycle and tools such as Selenium and JMeter.','🧪','Core CS',13);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('technical-interview','Technical Interview Preparation','How to prepare for the technical round: projects, core subjects and coding.','💼','Placement',14);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('hr-interview','HR Interview Preparation','Answer common HR questions with confidence using clear structure.','🤝','Placement',15);
INSERT INTO subjects (slug,name,description,icon,category,display_order) VALUES ('company-placement','Company Placement Preparation','General preparation guides for service-company hiring drives. Not affiliated with any company.','🏢','Placement',16);

-- topics: Java Programming
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='java'),'Introduction to Java','Beginner','Java is a high-level, object-oriented language. Source code is compiled into bytecode that runs on the Java Virtual Machine (JVM), so the same program runs on Windows, Linux and macOS. Every Java application starts executing from the main method.','public class Main {
    public static void main(String[] args) {
        System.out.println("Hello, CuriousFreaks!");
    }
}','Change the program so that it prints your name and your college on two lines.',1),
((SELECT id FROM subjects WHERE slug='java'),'Variables and Data Types','Beginner','A variable is a named memory location. Java is statically typed, so every variable has a type. The eight primitive types are byte, short, int, long, float, double, char and boolean. String is a class, not a primitive.','int age = 20;
double cgpa = 8.5;
char grade = ''A'';
boolean placed = false;
String name = "Asha";','Declare variables for a student''s roll number, name and marks and print them.',2),
((SELECT id FROM subjects WHERE slug='java'),'Operators','Beginner','Arithmetic operators are + - * / and %. Relational operators (==, !=, <, >) give a boolean. Logical operators are && (and), || (or) and ! (not). Dividing two ints truncates the result, so 7 / 2 is 3 while 7 % 2 is 1.','int a = 7, b = 2;
System.out.println(a / b);   // 3
System.out.println(a % b);   // 1
System.out.println(a > b && b > 0); // true','Predict the output of 10 / 4, 10 % 4 and 10 / 4.0 before running them.',3),
((SELECT id FROM subjects WHERE slug='java'),'Conditional Statements','Beginner','Use if, else if and else to choose between paths. switch compares one value against many cases and needs break to stop falling through (the arrow form in newer Java versions does not fall through). The ternary operator condition ? a : b is a short if-else.','int marks = 72;
if (marks >= 75) System.out.println("Distinction");
else if (marks >= 40) System.out.println("Pass");
else System.out.println("Fail");','Read a number and print whether it is positive, negative or zero.',4),
((SELECT id FROM subjects WHERE slug='java'),'Loops','Beginner','A loop repeats code. for is used when the count is known, while when it depends on a condition, and do-while runs the body at least once. break leaves the loop and continue skips to the next iteration.','for (int i = 1; i <= 5; i++) {
    System.out.println(i * i);
}','Print the multiplication table of a number and the sum of the first n natural numbers.',5),
((SELECT id FROM subjects WHERE slug='java'),'Patterns','Beginner','Pattern programs use nested loops: the outer loop controls the rows and the inner loop controls the columns (or spaces) in each row. Work out how the number of items in a row depends on the row number.','for (int i = 1; i <= 4; i++) {
    for (int j = 1; j <= i; j++) System.out.print("* ");
    System.out.println();
}','Print a right-angled number triangle and an inverted star triangle.',6),
((SELECT id FROM subjects WHERE slug='java'),'Arrays','Beginner','An array stores a fixed number of values of one type. Indexes start at 0 and the last index is length - 1. Accessing an index outside this range throws ArrayIndexOutOfBoundsException.','int[] marks = {80, 65, 90};
int sum = 0;
for (int m : marks) sum += m;
System.out.println(sum / (double) marks.length);','Find the largest element and reverse an array in place.',7),
((SELECT id FROM subjects WHERE slug='java'),'Strings','Beginner','Strings are immutable objects. Common methods are length(), charAt(), substring(), indexOf(), toUpperCase() and equals(). Compare contents with equals(), not ==, because == compares references. Use StringBuilder when you modify text repeatedly.','String s = "placement";
System.out.println(s.length() + " " + s.charAt(0) + " " + s.substring(5));
System.out.println(new StringBuilder(s).reverse());','Check whether a string is a palindrome and count its vowels.',8),
((SELECT id FROM subjects WHERE slug='java'),'Methods','Intermediate','A method groups statements under a name so they can be reused. It has a return type, a name and parameters. Java passes arguments by value. Method overloading means several methods share a name but differ in their parameter lists.','static int square(int x) { return x * x; }
static double square(double x) { return x * x; }','Write a method that returns the maximum of three numbers.',9),
((SELECT id FROM subjects WHERE slug='java'),'Recursion','Intermediate','Recursion is a method calling itself. Every recursive method needs a base case that stops the calls, and each call must move closer to that base case, otherwise a StackOverflowError occurs.','static long fact(int n) {
    if (n <= 1) return 1;      // base case
    return n * fact(n - 1);
}','Write recursive methods for the nth Fibonacci number and the sum of digits.',10),
((SELECT id FROM subjects WHERE slug='java'),'OOP Concepts','Intermediate','A class is a blueprint and an object is an instance of it. A constructor initialises an object and this refers to the current object. The four pillars are encapsulation, inheritance, polymorphism and abstraction.','class Student {
    String name; int marks;
    Student(String name, int marks) { this.name = name; this.marks = marks; }
    void show() { System.out.println(name + " " + marks); }
}','Create a BankAccount class with deposit and withdraw methods.',11),
((SELECT id FROM subjects WHERE slug='java'),'Inheritance','Intermediate','Inheritance lets a subclass reuse the fields and methods of a superclass using extends. super refers to the parent class. Java allows single inheritance of classes, while a class can implement many interfaces.','class Animal { void eat() { System.out.println("eating"); } }
class Dog extends Animal { void bark() { System.out.println("barking"); } }','Create Person and Student classes where Student extends Person.',12),
((SELECT id FROM subjects WHERE slug='java'),'Polymorphism','Intermediate','Polymorphism means one interface, many forms. Compile-time polymorphism is method overloading. Run-time polymorphism is method overriding, where the method that runs depends on the actual object type.','class Shape { double area() { return 0; } }
class Circle extends Shape {
    double r = 2;
    @Override double area() { return Math.PI * r * r; }
}','Override area() in Rectangle and Circle and call it through a Shape reference.',13),
((SELECT id FROM subjects WHERE slug='java'),'Abstraction','Intermediate','Abstraction hides implementation details and shows only essential behaviour. An abstract class can have both abstract and concrete methods and cannot be instantiated. An interface declares behaviour that implementing classes must provide.','interface Payment { void pay(double amount); }
class Upi implements Payment {
    public void pay(double amount) { System.out.println("Paid " + amount); }
}','Design a Vehicle abstract class with Car and Bike subclasses.',14),
((SELECT id FROM subjects WHERE slug='java'),'Encapsulation','Intermediate','Encapsulation binds data and the methods that use it, and hides the data with private fields. Public getters and setters give controlled access, which allows validation.','class Account {
    private double balance;
    public double getBalance() { return balance; }
    public void deposit(double amt) { if (amt > 0) balance += amt; }
}','Make a Student class that rejects negative marks in its setter.',15),
((SELECT id FROM subjects WHERE slug='java'),'Exception Handling','Intermediate','An exception is an event that disrupts normal flow. Use try to wrap risky code, catch to handle it and finally for cleanup that always runs. Checked exceptions must be handled or declared with throws, while unchecked exceptions (RuntimeException subclasses) need not be.','try {
    int r = 10 / 0;
} catch (ArithmeticException e) {
    System.out.println("Cannot divide by zero");
} finally {
    System.out.println("done");
}','Create a custom exception InvalidAgeException and throw it when age is below 18.',16),
((SELECT id FROM subjects WHERE slug='java'),'Collections','Intermediate','The Collections Framework provides ready-made data structures. ArrayList is a resizable array, LinkedList a doubly linked list, HashSet stores unique elements and HashMap stores key-value pairs. Generics such as List<String> make collections type-safe.','List<String> names = new ArrayList<>();
names.add("Asha"); names.add("Ravi");
Map<String, Integer> marks = new HashMap<>();
marks.put("Asha", 90);','Count the frequency of each word in a sentence using a HashMap.',17),
((SELECT id FROM subjects WHERE slug='java'),'File Handling','Advanced','Java reads and writes files through java.io and java.nio.file. Wrap readers and writers in try-with-resources so they are closed automatically. Note: the online Coding Playground blocks file access for safety, so practise this topic in your own IDE.','try (BufferedReader br = new BufferedReader(new FileReader("data.txt"))) {
    String line;
    while ((line = br.readLine()) != null) System.out.println(line);
} catch (IOException e) { e.printStackTrace(); }','Write a program that copies one text file into another.',18),
((SELECT id FROM subjects WHERE slug='java'),'JDBC','Advanced','JDBC (Java Database Connectivity) connects Java programs to relational databases. Steps: add the driver, open a Connection, create a PreparedStatement, execute it and read the ResultSet. PreparedStatement prevents SQL injection because values are sent as parameters.','try (Connection c = DriverManager.getConnection(url, user, pass);
     PreparedStatement ps = c.prepareStatement("SELECT name FROM students WHERE id = ?")) {
    ps.setInt(1, 101);
    ResultSet rs = ps.executeQuery();
    while (rs.next()) System.out.println(rs.getString("name"));
}','Build a console app that inserts and lists students in MySQL.',19),
((SELECT id FROM subjects WHERE slug='java'),'Java Interview Questions','Intermediate','JDK is the development kit (compiler and tools), JRE is the runtime environment and JVM executes bytecode. == compares references for objects while equals() compares contents. String literals live in the string pool. An abstract class can hold state and constructors; an interface defines a contract and supports multiple implementation. ArrayList is backed by an array (fast random access); LinkedList is a linked list (fast insertion at the ends). HashMap stores entries in buckets chosen by the key''s hashCode(), so equal keys must have equal hash codes.',NULL,'Explain the difference between final, finally and finalize.',20),
((SELECT id FROM subjects WHERE slug='java'),'Java Coding Problems','Advanced','Practise these classics in the Coding Playground: reverse a string, palindrome check, Fibonacci series, prime check, largest and second largest element, anagram check, frequency of characters, remove duplicates from an array, and matrix transpose. Aim to explain the time complexity of each solution.',NULL,'Solve the problems listed in the Coding Playground and note the time complexity of each.',21);

-- topics: Python Programming
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='python'),'Introduction to Python','Beginner','Python is an interpreted, dynamically typed language known for readable syntax. Blocks are defined by indentation, not braces. You can run code in a file or in the interactive shell.','print("Hello, CuriousFreaks!")','Print your name and age using one print statement.',1),
((SELECT id FROM subjects WHERE slug='python'),'Variables and Data Types','Beginner','Python variables need no type declaration. Common types are int, float, str, bool, list, tuple, set and dict. Use type() to check a value''s type.','x = 10
name = "Asha"
print(type(x), type(name))','Swap two variables without a third variable.',2),
((SELECT id FROM subjects WHERE slug='python'),'Operators and Input','Beginner','Besides + - * / and %, Python has // for floor division and ** for power. input() always returns a string, so convert with int() or float().','a = int(input())
print(a // 2, a % 2, a ** 2)','Read two numbers and print their sum, difference and product.',3),
((SELECT id FROM subjects WHERE slug='python'),'Conditional Statements','Beginner','Use if, elif and else. Conditions end with a colon and the body is indented. and, or and not combine conditions.','n = int(input())
if n % 2 == 0:
    print("Even")
else:
    print("Odd")','Find the largest of three numbers.',4),
((SELECT id FROM subjects WHERE slug='python'),'Loops','Beginner','for iterates over a sequence such as range(), a list or a string. while repeats as long as a condition is true. break and continue work as in other languages.','for i in range(1, 6):
    print(i * i)','Print the factors of a number.',5),
((SELECT id FROM subjects WHERE slug='python'),'Lists, Tuples and Sets','Intermediate','A list is an ordered, mutable collection. A tuple is ordered and immutable. A set holds unique, unordered items. Lists support slicing, append(), pop() and sort().','nums = [4, 1, 3]
nums.append(2); nums.sort()
print(nums, nums[1:3], set([1, 1, 2]))','Remove duplicates from a list while keeping the order.',6),
((SELECT id FROM subjects WHERE slug='python'),'Dictionaries','Intermediate','A dictionary stores key-value pairs with fast lookup by key. Use get() to avoid KeyError and items() to loop over pairs.','marks = {"Asha": 90, "Ravi": 75}
for name, m in marks.items():
    print(name, m)','Count how many times each character appears in a string.',7),
((SELECT id FROM subjects WHERE slug='python'),'Functions','Intermediate','Functions are defined with def. They can have default arguments, keyword arguments and return multiple values. A lambda is a small anonymous function.','def area(r, pi=3.14159):
    return pi * r * r
print(area(2))','Write a function that checks whether a number is prime.',8),
((SELECT id FROM subjects WHERE slug='python'),'Strings','Intermediate','Strings are immutable sequences. Useful methods include upper(), lower(), strip(), split(), join(), replace() and find(). f-strings format values inside text.','s = "  placement  "
print(s.strip().title(), f"length={len(s.strip())}")','Reverse the words of a sentence.',9),
((SELECT id FROM subjects WHERE slug='python'),'Object-Oriented Programming','Intermediate','Python supports classes, objects, inheritance and polymorphism. __init__ is the constructor and self refers to the current object.','class Student:
    def __init__(self, name):
        self.name = name
    def hello(self):
        return "Hi " + self.name','Create a BankAccount class with deposit and withdraw.',10),
((SELECT id FROM subjects WHERE slug='python'),'Exception Handling','Intermediate','Use try, except, else and finally. Catch specific exceptions such as ValueError or ZeroDivisionError instead of a bare except.','try:
    n = int(input())
except ValueError:
    print("Enter a number")','Handle division by zero in a calculator.',11),
((SELECT id FROM subjects WHERE slug='python'),'File Handling','Advanced','open() with the with statement closes the file automatically. Modes include r (read), w (write, overwrites), a (append). Note: the online playground blocks file access, so practise locally.','with open("notes.txt", "w") as f:
    f.write("hello")','Count the words in a text file.',12);

-- topics: C Programming
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='c-programming'),'Introduction to C','Beginner','C is a procedural language close to the hardware and the base of many systems. A program begins at main(). Source code is compiled to machine code before running.','#include <stdio.h>
int main() {
    printf("Hello, CuriousFreaks!\\n");
    return 0;
}','Print a three line address using printf.',1),
((SELECT id FROM subjects WHERE slug='c-programming'),'Variables and Data Types','Beginner','Basic types are int, float, double and char. Format specifiers such as %d, %f, %c and %s are used with printf and scanf. scanf needs the address of the variable, for example &x.','int x; float y;
scanf("%d %f", &x, &y);
printf("%d %.2f\\n", x, y);','Read two numbers and print their average.',2),
((SELECT id FROM subjects WHERE slug='c-programming'),'Operators','Beginner','C has arithmetic, relational, logical, bitwise and assignment operators. Integer division truncates and % gives the remainder. Bitwise operators (&, |, ^, <<, >>) work on individual bits.','printf("%d %d", 9 / 2, 9 % 2);','Check whether a number is a power of two using bitwise AND.',3),
((SELECT id FROM subjects WHERE slug='c-programming'),'Control Statements','Beginner','Use if, else if, else and switch for decisions. Each switch case should end with break.','if (n % 2 == 0) printf("Even"); else printf("Odd");','Print the grade for a mark using if-else ladder.',4),
((SELECT id FROM subjects WHERE slug='c-programming'),'Loops','Beginner','for, while and do-while repeat statements. Take care that the loop condition eventually becomes false.','for (int i = 1; i <= 5; i++) printf("%d ", i);','Print the Fibonacci series up to n terms.',5),
((SELECT id FROM subjects WHERE slug='c-programming'),'Arrays','Intermediate','An array is a block of contiguous elements of the same type. C does not check bounds, so writing outside the array causes undefined behaviour.','int a[5] = {1, 2, 3, 4, 5};
int sum = 0;
for (int i = 0; i < 5; i++) sum += a[i];','Find the second largest element of an array.',6),
((SELECT id FROM subjects WHERE slug='c-programming'),'Functions','Intermediate','Functions split a program into reusable parts. C passes arguments by value; to modify the caller''s variable pass its address.','int square(int x) { return x * x; }','Write a function to swap two numbers using pointers.',7),
((SELECT id FROM subjects WHERE slug='c-programming'),'Pointers','Intermediate','A pointer stores the address of another variable. & gives an address and * dereferences it. Pointers allow call by reference, dynamic arrays and efficient data structures.','int x = 10; int *p = &x;
*p = 20;   // x is now 20','Print the elements of an array using pointer arithmetic.',8),
((SELECT id FROM subjects WHERE slug='c-programming'),'Strings','Intermediate','A C string is a char array ending with the null character ''\\0''. string.h provides strlen, strcpy, strcmp and strcat.','char s[] = "CF";
printf("%zu", strlen(s));','Write your own strlen function.',9),
((SELECT id FROM subjects WHERE slug='c-programming'),'Structures and Dynamic Memory','Advanced','A struct groups different types under one name. malloc() allocates heap memory and free() releases it. Forgetting free() causes memory leaks.','int *a = malloc(5 * sizeof(int));
if (a != NULL) { a[0] = 1; free(a); }','Create an array of student structures and sort by marks.',10);

-- topics: C++ Programming
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='cpp'),'Introduction to C++','Beginner','C++ extends C with object-oriented and generic programming. It is widely used in competitive programming because of the Standard Template Library (STL).','#include <iostream>
using namespace std;
int main() { cout << "Hello, CuriousFreaks!"; return 0; }','Print your name using cout.',1),
((SELECT id FROM subjects WHERE slug='cpp'),'Input and Output','Beginner','cin reads input and cout prints output. The operators >> and << chain values. endl or ''\\n'' ends a line.','int a, b; cin >> a >> b;
cout << a + b << "\\n";','Read three numbers and print the largest.',2),
((SELECT id FROM subjects WHERE slug='cpp'),'References and Pointers','Intermediate','A reference is an alias for an existing variable and must be initialised. Passing by reference avoids copying and lets a function change the caller''s variable.','void inc(int &x) { x++; }','Write swap using references.',3),
((SELECT id FROM subjects WHERE slug='cpp'),'Classes and Objects','Intermediate','A class bundles data members and member functions. Access specifiers are public, private and protected.','class Student {
  string name;
public:
  Student(string n) : name(n) {}
  void show() { cout << name; }
};','Create a Rectangle class with area and perimeter.',4),
((SELECT id FROM subjects WHERE slug='cpp'),'Constructors and Destructors','Intermediate','A constructor runs when an object is created and a destructor (~ClassName) when it is destroyed. A destructor is the place to release resources.','~Student() { cout << "object destroyed"; }','Print a message in the constructor and destructor and observe the order.',5),
((SELECT id FROM subjects WHERE slug='cpp'),'Inheritance','Intermediate','A derived class reuses a base class using a colon, for example class B : public A. C++ supports multiple inheritance.','class Dog : public Animal { };','Model Shape, Circle and Rectangle classes.',6),
((SELECT id FROM subjects WHERE slug='cpp'),'Polymorphism and Virtual Functions','Advanced','A virtual function lets the call be resolved at run time using the object''s real type. Use virtual destructors in base classes that are deleted through a base pointer.','struct Shape { virtual double area() { return 0; } };','Store different shapes in a vector of Shape pointers and print their areas.',7),
((SELECT id FROM subjects WHERE slug='cpp'),'STL Containers','Intermediate','The STL offers vector, list, set, map, stack and queue plus algorithms such as sort and find. vector is a resizable array and map stores sorted key-value pairs.','vector<int> v = {3, 1, 2};
sort(v.begin(), v.end());','Use a map to count word frequencies.',8),
((SELECT id FROM subjects WHERE slug='cpp'),'Templates','Advanced','Templates let one function or class work with many types. The compiler generates the code for each type used.','template <typename T> T maxOf(T a, T b) { return a > b ? a : b; }','Write a generic swap function.',9);

-- topics: Data Structures and Algorithms
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='dsa'),'Arrays','Beginner','An array stores elements in contiguous memory, so access by index is O(1). Insertion or deletion in the middle is O(n) because elements shift. Common techniques are two pointers, prefix sums and the sliding window.','int max = a[0];
for (int x : a) if (x > max) max = x;','Move all zeros to the end of an array while keeping the order of other elements.',1),
((SELECT id FROM subjects WHERE slug='dsa'),'Strings','Beginner','Strings are sequences of characters. Frequent interview tasks are palindromes, anagrams, character frequency and substring search. A frequency array of size 26 solves many lowercase-letter problems in O(n).',NULL,'Check whether two strings are anagrams in O(n).',2),
((SELECT id FROM subjects WHERE slug='dsa'),'Linked Lists','Intermediate','A linked list stores nodes that point to the next node. Insertion at the head is O(1) but access by position is O(n). Typical problems: reverse a list, detect a cycle with slow and fast pointers, and find the middle node.','class Node { int data; Node next; Node(int d) { data = d; } }','Reverse a singly linked list iteratively.',3),
((SELECT id FROM subjects WHERE slug='dsa'),'Stacks','Intermediate','A stack is last-in first-out (LIFO) with push, pop and peek in O(1). Uses include balanced parentheses checking, undo operations and evaluating expressions.',NULL,'Check whether a string of brackets is balanced.',4),
((SELECT id FROM subjects WHERE slug='dsa'),'Queues','Intermediate','A queue is first-in first-out (FIFO) with enqueue and dequeue in O(1). Variants are circular queue, deque and priority queue. Queues drive breadth-first search and scheduling.',NULL,'Implement a queue using two stacks.',5),
((SELECT id FROM subjects WHERE slug='dsa'),'Searching','Beginner','Linear search checks each element in O(n). Binary search works on sorted data and halves the range each step, giving O(log n).','int lo = 0, hi = n - 1;
while (lo <= hi) {
    int mid = lo + (hi - lo) / 2;
    if (a[mid] == key) return mid;
    if (a[mid] < key) lo = mid + 1; else hi = mid - 1;
}','Find the first and last position of a key in a sorted array.',6),
((SELECT id FROM subjects WHERE slug='dsa'),'Sorting','Intermediate','Bubble, selection and insertion sort take O(n^2) in the worst case. Merge sort is O(n log n) always and needs extra space. Quick sort is O(n log n) on average and O(n^2) in the worst case. Know which sorts are stable (merge, insertion, bubble).',NULL,'Sort an array of 0s, 1s and 2s in one pass.',7),
((SELECT id FROM subjects WHERE slug='dsa'),'Recursion and Backtracking','Intermediate','Recursion solves a problem through smaller copies of itself. Backtracking tries choices and undoes them when they fail, as in generating subsets, permutations and the N-Queens puzzle.',NULL,'Generate all subsets of an array.',8),
((SELECT id FROM subjects WHERE slug='dsa'),'Trees','Advanced','A tree is a hierarchy of nodes. In a binary tree each node has at most two children. Traversals are inorder, preorder, postorder (depth-first) and level order (breadth-first). A binary search tree keeps smaller values on the left, so search is O(h), where h is the height.',NULL,'Find the height of a binary tree and check whether it is a BST.',9),
((SELECT id FROM subjects WHERE slug='dsa'),'Graphs','Advanced','A graph has vertices and edges and is stored as an adjacency list or matrix. Breadth-first search (BFS) uses a queue and finds shortest paths in unweighted graphs. Depth-first search (DFS) uses recursion or a stack. Both run in O(V + E) with an adjacency list.',NULL,'Count the connected components of a graph.',10),
((SELECT id FROM subjects WHERE slug='dsa'),'Hashing','Intermediate','A hash table maps keys to buckets using a hash function, giving average O(1) insert, delete and lookup. Collisions are handled by chaining or open addressing. HashMap and HashSet are the usual tools for frequency counting and two-sum style problems.',NULL,'Find two numbers in an array whose sum equals a target.',11),
((SELECT id FROM subjects WHERE slug='dsa'),'Dynamic Programming','Advanced','Dynamic programming solves overlapping subproblems once and stores results (memoization or tabulation). Identify the state, the transition and the base case. Classic problems: Fibonacci, climbing stairs, 0/1 knapsack, longest common subsequence and coin change.','int[] dp = new int[n + 1];
dp[0] = 1; dp[1] = 1;
for (int i = 2; i <= n; i++) dp[i] = dp[i - 1] + dp[i - 2];','Find the minimum number of coins needed to make a given amount.',12);

-- topics: Quantitative Aptitude
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='aptitude'),'Number System','Beginner','Know divisibility rules: by 3 if the digit sum is divisible by 3, by 9 likewise with 9, by 4 if the last two digits are, by 11 if the difference between the sums of alternate digits is 0 or a multiple of 11. For two numbers, HCF x LCM = product of the numbers. A prime has exactly two factors.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Beginner','x% of y = (x x y) / 100. If a value rises by a% and then falls by b%, the net change is a - b - (ab / 100) percent. Percentage change = (change / original) x 100.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='aptitude'),'Profit and Loss','Beginner','Profit = SP - CP and Loss = CP - SP. Profit% = (Profit / CP) x 100. SP = CP x (100 + Profit%) / 100. Discount is given on the marked price: SP = MP x (100 - Discount%) / 100.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='aptitude'),'Simple Interest','Beginner','SI = (P x R x T) / 100 where P is principal, R the rate per year and T the time in years. Amount = P + SI. Interest is the same every year.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='aptitude'),'Compound Interest','Intermediate','Amount A = P (1 + R/100)^T when compounded yearly, and CI = A - P. For half-yearly compounding use rate R/2 and time 2T. For 2 years, CI - SI = P (R/100)^2.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ratio and Proportion','Beginner','If a : b = c : d then a x d = b x c. To divide an amount in the ratio a : b, the shares are a/(a+b) and b/(a+b) of it. In partnerships, profit is shared in the ratio of (investment x time).',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='aptitude'),'Average','Beginner','Average = sum of values / number of values. If a car travels equal distances at speeds x and y, the average speed is 2xy / (x + y), not (x + y) / 2.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='aptitude'),'Time and Work','Intermediate','If A does a job in a days, A''s one-day work is 1/a. A and B together take ab / (a + b) days. Wages are shared in the ratio of work done. Total work can be taken as the LCM of the given days to simplify.',NULL,NULL,8),
((SELECT id FROM subjects WHERE slug='aptitude'),'Pipes and Cisterns','Intermediate','An inlet pipe fills a tank (positive work) and an outlet empties it (negative work). If an inlet fills in a hours and an outlet empties in b hours (b > a), both together fill the tank in ab / (b - a) hours.',NULL,NULL,9),
((SELECT id FROM subjects WHERE slug='aptitude'),'Speed, Time and Distance','Beginner','Distance = Speed x Time. To convert km/h to m/s multiply by 5/18, and m/s to km/h by 18/5. Relative speed is the sum of speeds for opposite directions and the difference for the same direction.',NULL,NULL,10),
((SELECT id FROM subjects WHERE slug='aptitude'),'Problems on Trains','Intermediate','A train of length L crossing a pole covers L. Crossing a platform of length P covers L + P. Two trains moving in opposite directions cross in (L1 + L2) / (S1 + S2); in the same direction in (L1 + L2) / (S1 - S2).',NULL,NULL,11),
((SELECT id FROM subjects WHERE slug='aptitude'),'Probability','Intermediate','Probability = favourable outcomes / total outcomes, always between 0 and 1. A die has 6 outcomes, a coin 2 and a deck 52 cards. P(not A) = 1 - P(A). For independent events P(A and B) = P(A) x P(B).',NULL,NULL,12),
((SELECT id FROM subjects WHERE slug='aptitude'),'Permutation and Combination','Advanced','n! = n x (n-1) x ... x 1. Permutations (order matters): nPr = n! / (n-r)!. Combinations (order does not matter): nCr = n! / (r! (n-r)!). Arrangements of n items with repeats: n! / (p! q! ...).',NULL,NULL,13),
((SELECT id FROM subjects WHERE slug='aptitude'),'Mixtures and Alligation','Advanced','Alligation: (quantity of cheaper) / (quantity of dearer) = (dearer price - mean price) / (mean price - cheaper price). It finds the ratio in which two ingredients must be mixed to get a given mean price.',NULL,NULL,14),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ages','Intermediate','Assume the present age as a variable (x), write the given statements as equations and solve. Remember that after t years every person''s age increases by t, so the difference between two ages never changes.',NULL,NULL,15),
((SELECT id FROM subjects WHERE slug='aptitude'),'Data Interpretation','Advanced','Data interpretation uses tables, bar graphs, line graphs and pie charts. Read the title, units and scale first. Practise percentage change, ratio and average calculations, and approximate to speed up.',NULL,NULL,16);

-- topics: Logical Reasoning
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Beginner','Find the rule: constant difference (arithmetic), constant ratio (geometric), squares or cubes, or differences that themselves form a pattern. Check the differences of differences if the pattern is not obvious.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Alphabet Series','Beginner','Write positions A=1 to Z=26. The opposite letter of a letter at position n is at 27 - n. Look for fixed jumps, alternating jumps and reversed order.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Coding and Decoding','Beginner','Letters are replaced by other letters, numbers or symbols following a fixed rule, such as shifting by a constant or using the opposite letter. Find the rule from the example and apply it to the question.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Blood Relations','Intermediate','Draw a family tree. Use symbols for gender and generation and read statements step by step, starting from the person you know most about. Remember that a mother''s brother is a maternal uncle.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Directions','Beginner','Draw the path on paper using North, South, East and West. For the final distance from the start use the Pythagoras theorem when the path ends diagonally. Left and right turns depend on the direction you are facing.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Seating Arrangements','Advanced','Sketch the row or circle and place fixed information first. In a circle facing the centre, your left is the clockwise direction; facing outward it reverses. Use elimination for the remaining positions.',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Syllogisms','Intermediate','Draw Venn diagrams for each statement (All, Some, No). A conclusion follows only if it is true in every possible diagram. Remember that "Some A are B" and "Some A are not B" are different statements.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Puzzles','Advanced','Build a table of persons against attributes and fill it using definite clues first. Cross out impossible combinations. Work with one clue at a time and re-read after each deduction.',NULL,NULL,8),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Intermediate','The angle between the hands at H hours M minutes is |30H - 5.5M| degrees (take 360 minus this if it exceeds 180). The hands overlap 11 times in 12 hours and are opposite 11 times in 12 hours.',NULL,NULL,9),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Calendars','Intermediate','An ordinary year has 1 odd day and a leap year has 2. A century year is a leap year only if divisible by 400. To find a day of the week, count the odd days from a reference date and take the remainder after dividing by 7.',NULL,NULL,10);

-- topics: Verbal Ability
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Grammar','Beginner','Master subject-verb agreement, tenses, articles, prepositions and pronouns. A singular subject takes a singular verb ("The team is ready") and "each", "every" and "neither" take singular verbs.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Vocabulary','Beginner','Learn words in context rather than from long lists. Read daily, note new words with a sentence, and revise using word roots, prefixes and suffixes.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Synonyms','Beginner','A synonym has a similar meaning. Guess the meaning from the context of the sentence and eliminate options that do not fit its tone (positive or negative).',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Antonyms','Beginner','An antonym has the opposite meaning. Find the meaning of the given word first, then pick the option that is exactly opposite and not merely different.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Sentence Correction','Intermediate','Check the sentence for errors in tense, agreement, parallel structure and word choice. Choose the option that corrects the error without changing the meaning.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Reading Comprehension','Intermediate','Read the questions first, then the passage. Identify the main idea of each paragraph and answer from the passage, not from outside knowledge. Beware of extreme words such as always and never.',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Para Jumbles','Intermediate','Find the opening sentence that introduces the topic, then link sentences using pronouns, connectors and chronology. Look for mandatory pairs that must stay together.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Error Detection','Intermediate','Read each part of the sentence and look for common errors: subject-verb agreement, wrong preposition, tense mismatch, misuse of articles and comparatives.',NULL,NULL,8);

-- topics: SQL and DBMS
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='sql-dbms'),'SQL Basics','Beginner','SQL (Structured Query Language) is used to create, read, update and delete data in relational databases made of tables with rows and columns. A DBMS such as MySQL manages storage, security and concurrent access.','SELECT ''Hello, SQL'';','Create a students table with id, name and marks.',1),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'DDL - Data Definition Language','Beginner','DDL defines structure: CREATE, ALTER, DROP and TRUNCATE. DROP removes the table itself, while TRUNCATE removes all rows but keeps the table.','CREATE TABLE students (id INT PRIMARY KEY, name VARCHAR(50), marks INT);
ALTER TABLE students ADD email VARCHAR(100);','Add a column and then drop it.',2),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'DML - Data Manipulation Language','Beginner','DML changes data: INSERT, UPDATE and DELETE. Always use a WHERE clause with UPDATE and DELETE, otherwise every row is affected.','INSERT INTO students VALUES (1, ''Asha'', 90);
UPDATE students SET marks = 95 WHERE id = 1;
DELETE FROM students WHERE id = 1;','Insert five rows and update the marks of one student.',3),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'DCL - Data Control Language','Intermediate','DCL controls access: GRANT gives privileges and REVOKE removes them.','GRANT SELECT ON students TO ''reader''@''localhost'';
REVOKE SELECT ON students FROM ''reader''@''localhost'';',NULL,4),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'TCL - Transaction Control Language','Intermediate','TCL manages transactions: COMMIT saves changes, ROLLBACK undoes them and SAVEPOINT marks a point to roll back to.','START TRANSACTION;
UPDATE accounts SET balance = balance - 500 WHERE id = 1;
ROLLBACK;',NULL,5),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'SELECT','Beginner','SELECT reads data. Choose columns, use DISTINCT to remove duplicates and aliases with AS. SELECT * returns all columns, which is fine for learning but avoid it in real applications.','SELECT name, marks FROM students;','List the distinct marks in the table.',6),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'WHERE','Beginner','WHERE filters rows using =, <>, <, >, BETWEEN, IN, LIKE and IS NULL, combined with AND, OR and NOT.','SELECT * FROM students WHERE marks >= 60 AND name LIKE ''A%'';','Find students whose name ends with ''a''.',7),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'GROUP BY and HAVING','Intermediate','GROUP BY groups rows so aggregate functions (COUNT, SUM, AVG, MIN, MAX) work per group. HAVING filters groups after aggregation, while WHERE filters rows before it.','SELECT dept, AVG(marks) FROM students GROUP BY dept HAVING AVG(marks) > 60;','Count students in each department.',8),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'ORDER BY','Beginner','ORDER BY sorts results ascending (default) or DESC. LIMIT restricts the number of rows.','SELECT name, marks FROM students ORDER BY marks DESC LIMIT 3;','Find the top 3 scorers.',9),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Joins','Intermediate','A join combines rows from tables. INNER JOIN returns matching rows only. LEFT JOIN keeps all rows from the left table and fills NULL where nothing matches. RIGHT JOIN is the mirror image. A self join joins a table to itself.','SELECT s.name, d.dept_name FROM students s JOIN departments d ON s.dept_id = d.id;','List departments that have no students.',10),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Subqueries','Intermediate','A subquery is a query inside another query. It can return a single value, a list (used with IN) or a table. A correlated subquery refers to the outer query and runs per row.','SELECT name FROM students WHERE marks > (SELECT AVG(marks) FROM students);','Find the second highest mark using a subquery.',11),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Constraints','Intermediate','Constraints enforce data rules: PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK and DEFAULT. A foreign key keeps references between tables valid.','CREATE TABLE marks (id INT PRIMARY KEY, student_id INT, FOREIGN KEY (student_id) REFERENCES students(id));',NULL,12),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Normalization','Advanced','Normalization removes redundancy. 1NF: atomic values. 2NF: 1NF and no partial dependency on part of a composite key. 3NF: 2NF and no transitive dependency. BCNF: every determinant is a candidate key.',NULL,'Normalize a table that stores student, course and instructor details together.',13),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Keys','Intermediate','A super key identifies rows uniquely. A candidate key is a minimal super key. The primary key is the chosen candidate key and cannot be NULL. A foreign key references a primary key in another table. A composite key uses more than one column.',NULL,NULL,14),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Transactions','Advanced','A transaction is a unit of work that follows ACID: Atomicity (all or nothing), Consistency (rules stay valid), Isolation (transactions do not disturb each other) and Durability (committed data survives failures).',NULL,NULL,15),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'SQL Interview Questions','Intermediate','Typical questions: difference between DELETE, TRUNCATE and DROP; WHERE vs HAVING; INNER vs LEFT join; primary key vs unique key; what is an index and its trade-off (faster reads, slower writes); find the nth highest salary; find duplicate rows with GROUP BY and HAVING COUNT(*) > 1.',NULL,'Write a query to find duplicate emails in a users table.',16);

-- topics: Operating Systems
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='operating-systems'),'Introduction to Operating Systems','Beginner','An operating system manages hardware and provides services to programs. Main functions are process management, memory management, file management, device management and security. Examples are Windows, Linux and Android.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Processes and Threads','Beginner','A process is a program in execution with its own memory. A thread is a lightweight unit inside a process and shares its memory. Process states are new, ready, running, waiting and terminated.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='operating-systems'),'CPU Scheduling','Intermediate','Scheduling decides which ready process runs next. FCFS is simple but can cause the convoy effect. SJF gives minimum average waiting time but needs burst times. Round Robin gives each process a time quantum and suits time-sharing. Priority scheduling can starve low priority processes, which aging solves.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Process Synchronization','Advanced','When processes share data, a race condition can occur. The critical section must be accessed by one process at a time. Tools are mutex locks and semaphores. Classic problems: producer-consumer, readers-writers and dining philosophers.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Deadlocks','Advanced','A deadlock needs four conditions together: mutual exclusion, hold and wait, no preemption and circular wait. Handling methods are prevention, avoidance (Banker''s algorithm), detection with recovery, and ignoring it.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Memory Management','Intermediate','Paging divides memory into fixed-size frames and pages and avoids external fragmentation. Segmentation divides memory by logical units. Internal fragmentation is wasted space inside an allocated block.',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Virtual Memory','Advanced','Virtual memory lets programs use more memory than the RAM by keeping parts on disk. A page fault occurs when a needed page is not in memory. Page replacement algorithms include FIFO, LRU and Optimal. Thrashing happens when the system spends more time swapping than executing.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='operating-systems'),'File Systems and Disk Scheduling','Intermediate','A file system organises data on storage using files and directories. Allocation methods are contiguous, linked and indexed. Disk scheduling algorithms such as FCFS, SSTF and SCAN decide the order of serving disk requests.',NULL,NULL,8);

-- topics: Computer Networks
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='computer-networks'),'OSI and TCP/IP Models','Beginner','The OSI model has seven layers: Physical, Data Link, Network, Transport, Session, Presentation and Application. The TCP/IP model has four: Network Access, Internet, Transport and Application. Each layer serves the one above it.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='computer-networks'),'IP Addressing and Subnetting','Intermediate','An IPv4 address has 32 bits written as four decimal numbers. A subnet mask separates the network part from the host part. With a /24 mask there are 256 addresses, of which 254 are usable for hosts. IPv6 uses 128-bit addresses.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='computer-networks'),'TCP and UDP','Intermediate','TCP is connection-oriented and reliable: it uses a three-way handshake, acknowledgements and retransmission. UDP is connectionless and faster but offers no delivery guarantee. Web pages use TCP; live video and DNS queries often use UDP.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='computer-networks'),'HTTP, HTTPS and DNS','Beginner','HTTP is the protocol of the web, with methods such as GET and POST. HTTPS adds TLS encryption. DNS translates domain names into IP addresses.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='computer-networks'),'Routing and Switching','Intermediate','A switch forwards frames within a network using MAC addresses. A router forwards packets between networks using IP addresses and routing tables. Routing protocols include RIP, OSPF and BGP.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='computer-networks'),'Network Devices','Beginner','Hub (broadcasts to all ports), switch, router, bridge, gateway, modem and access point. Know which layer each device works at: switches at Layer 2 and routers at Layer 3.',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='computer-networks'),'Error Detection and Flow Control','Advanced','Error detection methods include parity bit, checksum and CRC. Flow control stops a fast sender from overwhelming a slow receiver, for example with sliding window protocols.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='computer-networks'),'Network Security Basics','Intermediate','Core ideas: confidentiality, integrity and availability. Tools include firewalls, encryption, VPNs and digital certificates. Common threats are phishing, malware and denial-of-service attacks.',NULL,NULL,8);

-- topics: Software Engineering
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='software-engineering'),'Software Development Life Cycle','Beginner','The SDLC is the sequence of phases to build software: planning, requirement analysis, design, implementation, testing, deployment and maintenance.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='software-engineering'),'SDLC Models','Intermediate','Waterfall is sequential and suits stable requirements. The V-model pairs each development phase with a test phase. Iterative and incremental models deliver in parts. Spiral adds risk analysis in each loop. Agile delivers working software in short iterations.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Agile and Scrum','Intermediate','Agile values individuals, working software, customer collaboration and responding to change. In Scrum, work is done in sprints with roles Product Owner, Scrum Master and Development Team, and events such as sprint planning, daily stand-up, review and retrospective.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Requirements Engineering','Intermediate','Requirements are gathered, analysed, documented and validated. Functional requirements describe what the system does; non-functional requirements describe qualities such as performance, security and usability. A Software Requirements Specification (SRS) records them.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Software Design','Intermediate','Good design has high cohesion and low coupling. UML diagrams such as use case, class, sequence and activity diagrams model the system. The SOLID principles guide object-oriented design.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Version Control and Git','Beginner','Version control tracks changes to code. In Git, commit saves a snapshot, branch creates a parallel line of work, merge combines branches and push/pull share changes with a remote repository such as GitHub.',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Software Maintenance','Intermediate','Maintenance types are corrective (fix bugs), adaptive (new environment), perfective (improve features) and preventive (reduce future problems). Maintenance often costs more than initial development.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Project Management and Estimation','Advanced','Project management covers scheduling, resources, risk and quality. Estimation techniques include function points, COCOMO and expert judgement. A Gantt chart shows the schedule and the critical path shows the tasks that determine the minimum project duration.',NULL,NULL,8);

-- topics: Software Testing
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='software-testing'),'SDLC for Testers','Beginner','Testing happens in every SDLC phase. In Waterfall it is a separate phase after coding; in the V-model each development phase has a matching test level; in Agile testing runs continuously inside every sprint.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='software-testing'),'STLC - Software Testing Life Cycle','Beginner','STLC phases: requirement analysis, test planning, test case development, test environment setup, test execution and test closure. Each phase has entry and exit criteria.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='software-testing'),'Manual Testing','Beginner','Manual testing means a tester executes test cases by hand without automation tools. It suits exploratory, usability and ad-hoc testing. Its drawbacks are time, repetition and human error.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='software-testing'),'Black-box Testing','Beginner','Black-box testing checks behaviour against requirements without looking at the code. Techniques include equivalence partitioning, boundary value analysis, decision tables and state transition testing.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='software-testing'),'White-box Testing','Intermediate','White-box testing uses knowledge of the code structure. Coverage measures are statement, branch (decision) and path coverage. It is usually done by developers during unit testing.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='software-testing'),'Static Testing','Intermediate','Static testing finds defects without executing the code: reviews, walkthroughs, inspections and static analysis tools. It finds errors early, when they are cheapest to fix.',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='software-testing'),'Dynamic Testing','Intermediate','Dynamic testing executes the software with inputs and compares actual results with expected results. Functional and non-functional tests are dynamic.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='software-testing'),'Unit Testing','Beginner','Unit testing checks the smallest parts (methods, classes) in isolation, usually with frameworks such as JUnit. Mocks replace dependencies.','@Test
void addsTwoNumbers() {
    assertEquals(5, Calculator.add(2, 3));
}','Write unit tests for a method that checks whether a year is a leap year.',8),
((SELECT id FROM subjects WHERE slug='software-testing'),'Integration Testing','Intermediate','Integration testing checks that modules work together and that data passes correctly across interfaces. Approaches are top-down, bottom-up, big-bang and sandwich. Stubs replace lower modules and drivers replace upper modules.',NULL,NULL,9),
((SELECT id FROM subjects WHERE slug='software-testing'),'System Testing','Intermediate','System testing evaluates the complete integrated application against the specified requirements in an environment close to production.',NULL,NULL,10),
((SELECT id FROM subjects WHERE slug='software-testing'),'Acceptance Testing','Intermediate','Acceptance testing confirms the software is ready for delivery. User Acceptance Testing (UAT) is done by clients or end users. Alpha testing happens at the developer''s site and beta testing at the user''s site.',NULL,NULL,11),
((SELECT id FROM subjects WHERE slug='software-testing'),'Functional Testing','Beginner','Functional testing verifies what the system does: login, search, payment and other features, according to requirements.',NULL,NULL,12),
((SELECT id FROM subjects WHERE slug='software-testing'),'Non-functional Testing','Intermediate','Non-functional testing checks qualities such as performance, load, stress, security, usability, compatibility and reliability.',NULL,NULL,13),
((SELECT id FROM subjects WHERE slug='software-testing'),'Regression Testing','Intermediate','Regression testing re-runs earlier tests after a change to confirm that existing features still work. It is a prime candidate for automation.',NULL,NULL,14),
((SELECT id FROM subjects WHERE slug='software-testing'),'Smoke and Sanity Testing','Beginner','Smoke testing is a quick check of the main functions of a new build to decide whether it is stable enough for further testing. Sanity testing is a narrow check after a small change or fix to confirm that it works as intended.',NULL,NULL,15),
((SELECT id FROM subjects WHERE slug='software-testing'),'Boundary Value Analysis','Intermediate','Defects often occur at the edges of input ranges. For a field that accepts 18 to 60, test 17, 18, 19, 59, 60 and 61.','Valid range: 18 to 60
Test values: 17 (invalid), 18, 19, 59, 60, 61 (invalid)','Design boundary values for a password length of 8 to 16 characters.',16),
((SELECT id FROM subjects WHERE slug='software-testing'),'Equivalence Partitioning','Intermediate','Divide inputs into classes that the system treats alike and test one value from each class. For marks 0 to 100 the classes are below 0 (invalid), 0 to 100 (valid) and above 100 (invalid).',NULL,'Identify the equivalence classes for an age field that accepts 1 to 120.',17),
((SELECT id FROM subjects WHERE slug='software-testing'),'Test Case Design','Intermediate','A good test case has an ID, title, preconditions, steps, test data, expected result, actual result and status. Cases should be clear, independent and traceable to a requirement.','ID: TC_LOGIN_01
Title: Login with valid credentials
Steps: open login page; enter valid email and password; click Login
Expected: user lands on the dashboard','Write five test cases for a login page, including negative cases.',18),
((SELECT id FROM subjects WHERE slug='software-testing'),'Defect Life Cycle','Intermediate','A defect moves through New, Assigned, Open, Fixed, Retest, Verified and Closed. It may also be Rejected, Deferred or Reopened. A defect report records ID, summary, steps, severity, priority, environment and evidence.',NULL,NULL,19),
((SELECT id FROM subjects WHERE slug='software-testing'),'Selenium','Advanced','Selenium automates web browsers for functional and regression testing. WebDriver controls the browser and locators (id, name, CSS, XPath) find elements. Use waits instead of fixed sleeps.','WebDriver driver = new ChromeDriver();
driver.get("http://localhost:8080/login.html");
driver.findElement(By.id("email")).sendKeys("student@curiousfreaks.local");
driver.quit();','Automate the login test of the CuriousFreaks application.',20),
((SELECT id FROM subjects WHERE slug='software-testing'),'JMeter','Advanced','Apache JMeter is a tool for load and performance testing. A test plan contains a thread group (virtual users), samplers (requests), listeners (results) and assertions. Key metrics are response time, throughput and error rate.',NULL,NULL,21),
((SELECT id FROM subjects WHERE slug='software-testing'),'API Testing','Advanced','API testing checks endpoints directly: status codes, response body, headers, authentication and error handling. Tools include Postman and REST Assured. Test valid, invalid and missing inputs.','POST /api/auth/login  {"email":"x","password":"y"}
Expected: 401 with an error message','List test cases for the register API, including duplicate email.',22);

-- topics: Technical Interview Preparation
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='technical-interview'),'How the Technical Round Works','Beginner','Interviewers usually start with your introduction and projects, then ask core subjects (OOP, DBMS, OS, networks), one or two coding or logic problems and sometimes a quick puzzle. They look at fundamentals and how you think aloud, not only at the final answer.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='technical-interview'),'Explaining Your Projects','Beginner','Prepare a two-minute explanation: the problem, your role, the technology and why you chose it, one challenge you solved and what you would improve. Be ready for questions on every technology you list on your resume.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='technical-interview'),'OOP Questions','Intermediate','Revise the four pillars with real examples, abstract class vs interface, overloading vs overriding, constructors and exception handling.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='technical-interview'),'DBMS and SQL Questions','Intermediate','Be ready for keys, normalization, ACID, joins, indexes and writing queries live, such as the second highest salary.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='technical-interview'),'OS and Networks Questions','Intermediate','Common topics: process vs thread, deadlock conditions, scheduling, paging, OSI layers, TCP vs UDP and what happens when you type a URL in the browser.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='technical-interview'),'Coding Round Tips','Advanced','Clarify the problem, discuss an approach and its complexity before coding, handle edge cases, name variables clearly and test with a small example. If stuck, explain your thinking; partial progress is better than silence.',NULL,NULL,6);

-- topics: HR Interview Preparation
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='hr-interview'),'Tell Me About Yourself','Beginner','Use a short structure: present (education and key skills), past (relevant projects or internships) and future (what role you want). Keep it under two minutes and relevant to the job.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='hr-interview'),'Strengths and Weaknesses','Beginner','Choose strengths backed by an example. For weaknesses, name a real but non-critical one and explain what you are doing to improve it.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='hr-interview'),'Why Should We Hire You','Intermediate','Connect your skills and attitude to the role''s needs, give one concrete example of results, and show that you learn quickly.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='hr-interview'),'Where Do You See Yourself in Five Years','Intermediate','Show ambition aligned with the company: growing technical depth, taking more responsibility and contributing to larger projects.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='hr-interview'),'Behavioural Questions and the STAR Method','Intermediate','For questions such as "Tell me about a conflict in your team", answer with STAR: Situation, Task, Action, Result. Focus on what you did and what you learned.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='hr-interview'),'Relocation, Shifts and Salary Questions','Intermediate','Be honest and flexible without sounding desperate. For salary, say you are open to the company''s standard fresher package and are more interested in learning and growth.',NULL,NULL,6);

-- topics: Company Placement Preparation
INSERT INTO topics (subject_id,title,topic_level,content,code_example,practice_questions,sort_order) VALUES
((SELECT id FROM subjects WHERE slug='company-placement'),'How to Use These Guides','Beginner','These guides describe commonly reported stages of campus hiring at large IT service companies and what to practise. They are not official. Patterns, cut-offs and tests change every year, so always confirm details on the company''s careers page or your placement cell.',NULL,NULL,1),
((SELECT id FROM subjects WHERE slug='company-placement'),'TCS Preparation','Intermediate','Commonly reported stages: an online test (aptitude, reasoning, verbal, and coding for some roles), followed by technical and HR interviews. Focus on quantitative aptitude, logical reasoning, basic programming, a project you can explain and clear communication.',NULL,NULL,2),
((SELECT id FROM subjects WHERE slug='company-placement'),'Infosys Preparation','Intermediate','Commonly reported stages: online assessment (reasoning, maths, verbal, and for some roles pseudo-code or programming) and interviews. Practise logical reasoning, pseudocode tracing, puzzles and core fundamentals of one programming language.',NULL,NULL,3),
((SELECT id FROM subjects WHERE slug='company-placement'),'Wipro Preparation','Intermediate','Commonly reported stages: online assessment (aptitude, written communication and coding) and interviews. Practise aptitude speed, essay or email writing, and basic coding problems.',NULL,NULL,4),
((SELECT id FROM subjects WHERE slug='company-placement'),'Accenture Preparation','Intermediate','Commonly reported stages: cognitive and technical assessment (including pseudocode and common applications such as MS Office and networking basics) and communication assessment, then interviews. Revise fundamentals and speak clearly.',NULL,NULL,5),
((SELECT id FROM subjects WHERE slug='company-placement'),'Cognizant Preparation','Intermediate','Commonly reported stages: aptitude and technical online tests followed by interviews. Practise aptitude, logical reasoning, basic programming and SQL.',NULL,NULL,6),
((SELECT id FROM subjects WHERE slug='company-placement'),'Capgemini Preparation','Intermediate','Commonly reported stages: online games or aptitude, technical and communication assessments, and interviews. Practise reasoning, verbal ability and programming basics.',NULL,NULL,7),
((SELECT id FROM subjects WHERE slug='company-placement'),'HCL Preparation','Intermediate','Commonly reported stages: aptitude and technical tests followed by interviews. Revise aptitude, one programming language, DBMS and networking basics.',NULL,NULL,8);

INSERT INTO questions (subject_id,topic_tag,difficulty,question_text,option_a,option_b,option_c,option_d,correct_option,explanation) VALUES
((SELECT id FROM subjects WHERE slug='java'),'Introduction to Java','Easy','Which of these is the entry point of a Java application?','public static void main(String[] args)','public void start()','static void run()','void main()',0,'Execution begins at the public static void main(String[] args) method.'),
((SELECT id FROM subjects WHERE slug='java'),'Introduction to Java','Easy','Java source code is compiled into which form?','Machine code','Bytecode','Assembly','Script',1,'The compiler produces bytecode, which the JVM runs.'),
((SELECT id FROM subjects WHERE slug='java'),'Variables and Data Types','Easy','Which data type stores true or false?','int','char','boolean','String',2,'boolean holds true or false.'),
((SELECT id FROM subjects WHERE slug='java'),'Operators','Easy','What is the output of System.out.println(7 / 2);','3.5','3','4','2',1,'Both operands are int, so the result is truncated to 3.'),
((SELECT id FROM subjects WHERE slug='java'),'Strings','Medium','Which method should be used to compare the contents of two strings?','==','equals()','compare','is()',1,'equals() compares contents; == compares references.'),
((SELECT id FROM subjects WHERE slug='java'),'Arrays','Easy','What is the index of the last element of an array of length n?','n','n+1','n-1','0',2,'Indexing starts at 0, so the last index is n - 1.'),
((SELECT id FROM subjects WHERE slug='java'),'Loops','Medium','How many times does for(int i=0;i<5;i++) execute its body?','4','5','6','Infinite',1,'i takes values 0 to 4, which is 5 iterations.'),
((SELECT id FROM subjects WHERE slug='java'),'Inheritance','Medium','Which keyword is used to inherit a class in Java?','implements','extends','inherits','super',1,'A class inherits another class using extends.'),
((SELECT id FROM subjects WHERE slug='java'),'Polymorphism','Medium','Method overriding is an example of:','Compile-time polymorphism','Run-time polymorphism','Encapsulation','Abstraction',1,'The overridden method is chosen at run time based on the object type.'),
((SELECT id FROM subjects WHERE slug='java'),'Abstraction','Medium','Which of the following cannot be instantiated?','Concrete class','Abstract class','Final class','Static class',1,'Abstract classes cannot be instantiated directly.'),
((SELECT id FROM subjects WHERE slug='java'),'Exception Handling','Medium','Which block always executes whether or not an exception occurs?','try','catch','finally','throw',2,'finally runs in both cases (except when the JVM exits).'),
((SELECT id FROM subjects WHERE slug='java'),'Collections','Medium','Which collection does not allow duplicate elements?','ArrayList','LinkedList','HashSet','Vector',2,'A Set stores unique elements.'),
((SELECT id FROM subjects WHERE slug='java'),'Collections','Hard','In a HashMap, which two methods decide key equality and bucket?','toString and clone','equals and hashCode','compareTo and equals','finalize and hashCode',1,'hashCode finds the bucket and equals compares the keys in it.'),
((SELECT id FROM subjects WHERE slug='java'),'Recursion','Hard','What happens if a recursive method has no base case?','It returns 0','StackOverflowError','Compile error','It runs once',1,'Calls keep stacking until the stack overflows.'),
((SELECT id FROM subjects WHERE slug='java'),'JDBC','Hard','Which JDBC interface helps prevent SQL injection?','Statement','PreparedStatement','Connection','ResultSet',1,'PreparedStatement sends values as parameters, not as part of the SQL text.'),
((SELECT id FROM subjects WHERE slug='python'),'Introduction to Python','Easy','How does Python define a block of code?','Braces','Indentation','Semicolons','Parentheses',1,'Python uses indentation for blocks.'),
((SELECT id FROM subjects WHERE slug='python'),'Lists, Tuples and Sets','Easy','Which of these is immutable?','list','dict','tuple','set',2,'Tuples cannot be changed after creation.'),
((SELECT id FROM subjects WHERE slug='python'),'Operators and Input','Easy','What is the value of 7 // 2 in Python?','3.5','3','4','2',1,'// is floor division.'),
((SELECT id FROM subjects WHERE slug='python'),'Operators and Input','Medium','What type does input() return?','int','float','str','bool',2,'input() always returns a string.'),
((SELECT id FROM subjects WHERE slug='python'),'Dictionaries','Medium','Which method safely reads a missing key without an error?','get()','find()','fetch()','read()',0,'dict.get(key) returns None (or a default) for a missing key.'),
((SELECT id FROM subjects WHERE slug='python'),'Functions','Medium','What does a function return if it has no return statement?','0','None','Empty string','Error',1,'It returns None.'),
((SELECT id FROM subjects WHERE slug='c-programming'),'Pointers','Easy','Which operator gives the address of a variable in C?','*','&','#','@',1,'& is the address-of operator.'),
((SELECT id FROM subjects WHERE slug='c-programming'),'Strings','Easy','A C string ends with which character?','''\\n''','''\\0''',''' ''','''.''',1,'The null character marks the end of the string.'),
((SELECT id FROM subjects WHERE slug='c-programming'),'Variables and Data Types','Easy','Which format specifier prints an int?','%f','%c','%d','%s',2,'%d prints an integer.'),
((SELECT id FROM subjects WHERE slug='c-programming'),'Structures and Dynamic Memory','Medium','Which function allocates memory dynamically in C?','alloc','malloc','new','create',1,'malloc allocates memory on the heap.'),
((SELECT id FROM subjects WHERE slug='c-programming'),'Arrays','Medium','What happens when you access an array outside its bounds in C?','Compile error','Exception','Undefined behaviour','Returns 0',2,'C does not check bounds, so behaviour is undefined.'),
((SELECT id FROM subjects WHERE slug='c-programming'),'Operators','Medium','What is the value of 5 & 3 in C?','1','2','7','8',0,'0101 AND 0011 = 0001 which is 1.'),
((SELECT id FROM subjects WHERE slug='cpp'),'Input and Output','Easy','Which object is used to print output in C++?','cin','cout','print','echo',1,'cout prints to standard output.'),
((SELECT id FROM subjects WHERE slug='cpp'),'Classes and Objects','Easy','Which access specifier is the default for class members in C++?','public','private','protected','friend',1,'Class members are private by default.'),
((SELECT id FROM subjects WHERE slug='cpp'),'References and Pointers','Medium','A C++ reference must be:','Initialised when declared','Null','Dynamically allocated','Of type void',0,'A reference must refer to an existing object when it is declared.'),
((SELECT id FROM subjects WHERE slug='cpp'),'Polymorphism and Virtual Functions','Hard','Which keyword enables run-time polymorphism for a function?','static','virtual','const','inline',1,'A virtual function is resolved at run time.'),
((SELECT id FROM subjects WHERE slug='cpp'),'STL Containers','Medium','Which STL container stores sorted unique keys with values?','vector','map','stack','queue',1,'map stores key-value pairs sorted by key.'),
((SELECT id FROM subjects WHERE slug='cpp'),'Constructors and Destructors','Medium','The destructor of a class ClassName is written as:','~ClassName()','ClassName~()','delete ClassName()','ClassName.end()',0,'The destructor name is the class name prefixed with ~.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Searching','Easy','What is the time complexity of binary search?','O(n)','O(log n)','O(n log n)','O(1)',1,'The search range halves each step.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Stacks','Easy','Which data structure follows LIFO?','Queue','Stack','Array','Tree',1,'Stack is last in first out.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Queues','Easy','Which data structure follows FIFO?','Stack','Queue','Tree','Graph',1,'Queue is first in first out.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Sorting','Medium','What is the worst-case time complexity of quick sort?','O(n log n)','O(n^2)','O(n)','O(log n)',1,'A bad pivot choice leads to O(n^2).'),
((SELECT id FROM subjects WHERE slug='dsa'),'Sorting','Medium','Which sorting algorithm always runs in O(n log n)?','Bubble sort','Merge sort','Insertion sort','Selection sort',1,'Merge sort splits and merges in O(n log n) always.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Trees','Medium','Which traversal of a BST gives sorted order?','Preorder','Inorder','Postorder','Level order',1,'Inorder visits left, root, right, giving ascending order.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Graphs','Medium','Which data structure does BFS use?','Stack','Queue','Heap','Array only',1,'BFS uses a queue.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Hashing','Medium','Average time to look up a key in a hash table is:','O(1)','O(n)','O(log n)','O(n^2)',0,'With a good hash function lookup is O(1) on average.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Linked Lists','Hard','Which technique detects a cycle in a linked list?','Binary search','Slow and fast pointers','Two stacks','Recursion on length',1,'Floyd''s cycle detection uses slow and fast pointers.'),
((SELECT id FROM subjects WHERE slug='dsa'),'Dynamic Programming','Hard','Dynamic programming mainly avoids:','Sorting','Recomputing overlapping subproblems','Recursion','Loops',1,'It stores results of subproblems for reuse.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'DDL - Data Definition Language','Easy','Which command removes all rows but keeps the table structure?','DROP','TRUNCATE','REMOVE','CLEAR',1,'TRUNCATE empties the table and keeps its structure.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'SELECT','Easy','Which clause is used to sort query results?','GROUP BY','ORDER BY','SORT','HAVING',1,'ORDER BY sorts the result set.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'WHERE','Easy','Which operator matches a pattern in SQL?','LIKE','MATCH','SAME','PATTERN',0,'LIKE with % and _ matches patterns.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'GROUP BY and HAVING','Medium','Which clause filters groups after aggregation?','WHERE','HAVING','FILTER','LIMIT',1,'HAVING filters groups; WHERE filters rows.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Joins','Medium','Which join returns all rows from the left table and matching rows from the right?','INNER JOIN','LEFT JOIN','CROSS JOIN','SELF JOIN',1,'LEFT JOIN keeps every left row.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Keys','Medium','A primary key can contain:','NULL values','Duplicate values','Unique non-null values','Only text',2,'A primary key is unique and not null.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Normalization','Hard','A table in 2NF must not have:','Atomic values','Partial dependency','Primary key','Foreign key',1,'2NF removes partial dependency on a composite key.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'Transactions','Medium','In ACID, the letter ''A'' stands for:','Accuracy','Atomicity','Availability','Authorization',1,'Atomicity means all or nothing.'),
((SELECT id FROM subjects WHERE slug='sql-dbms'),'TCL - Transaction Control Language','Medium','Which command undoes the changes of the current transaction?','COMMIT','ROLLBACK','REVOKE','UNDO',1,'ROLLBACK reverts uncommitted changes.'),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Deadlocks','Medium','Which is NOT a necessary condition for deadlock?','Mutual exclusion','Hold and wait','Preemption','Circular wait',2,'Deadlock requires no preemption, not preemption.'),
((SELECT id FROM subjects WHERE slug='operating-systems'),'CPU Scheduling','Medium','Which scheduling algorithm uses a time quantum?','FCFS','SJF','Round Robin','Priority',2,'Round Robin gives each process a fixed quantum.'),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Processes and Threads','Easy','Threads of the same process share:','Stack','Registers','Memory (heap and code)','Program counter',2,'Threads share the process''s code and heap; each has its own stack and registers.'),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Virtual Memory','Medium','A page fault occurs when:','The page is in RAM','The needed page is not in RAM','The disk is full','The CPU is idle',1,'The page must be brought in from disk.'),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Memory Management','Medium','Paging avoids which type of fragmentation?','Internal','External','Both','Neither',1,'Fixed-size frames remove external fragmentation.'),
((SELECT id FROM subjects WHERE slug='operating-systems'),'Introduction to Operating Systems','Easy','Which is an operating system?','Oracle','Linux','Python','Chrome',1,'Linux is an operating system.'),
((SELECT id FROM subjects WHERE slug='computer-networks'),'OSI and TCP/IP Models','Easy','How many layers are there in the OSI model?','4','5','7','8',2,'The OSI model has seven layers.'),
((SELECT id FROM subjects WHERE slug='computer-networks'),'TCP and UDP','Easy','Which protocol is connectionless?','TCP','UDP','HTTP','FTP',1,'UDP is connectionless.'),
((SELECT id FROM subjects WHERE slug='computer-networks'),'HTTP, HTTPS and DNS','Easy','DNS is used to:','Encrypt data','Translate domain names to IP addresses','Assign MAC addresses','Route packets',1,'DNS maps names to IP addresses.'),
((SELECT id FROM subjects WHERE slug='computer-networks'),'IP Addressing and Subnetting','Medium','How many usable host addresses are in a /24 IPv4 network?','256','254','255','253',1,'256 addresses minus the network and broadcast addresses.'),
((SELECT id FROM subjects WHERE slug='computer-networks'),'Routing and Switching','Medium','A router works at which OSI layer?','Layer 1','Layer 2','Layer 3','Layer 4',2,'Routers operate at the Network layer.'),
((SELECT id FROM subjects WHERE slug='computer-networks'),'Network Devices','Easy','Which device forwards frames using MAC addresses?','Router','Switch','Modem','Repeater',1,'A switch uses MAC addresses.'),
((SELECT id FROM subjects WHERE slug='software-engineering'),'SDLC Models','Easy','Which SDLC model is strictly sequential?','Agile','Waterfall','Spiral','Scrum',1,'Waterfall completes each phase before the next.'),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Agile and Scrum','Medium','In Scrum, a fixed-length iteration is called:','Release','Sprint','Phase','Cycle',1,'Scrum work is done in sprints.'),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Software Design','Medium','Good software design has:','Low cohesion, high coupling','High cohesion, low coupling','High cohesion, high coupling','Low cohesion, low coupling',1,'Modules should be cohesive and loosely coupled.'),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Requirements Engineering','Medium','Response time of a system is a:','Functional requirement','Non-functional requirement','Design constraint only','Test case',1,'Performance is a non-functional requirement.'),
((SELECT id FROM subjects WHERE slug='software-engineering'),'Software Maintenance','Medium','Fixing bugs after release is which type of maintenance?','Corrective','Adaptive','Perfective','Preventive',0,'Corrective maintenance fixes defects.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Boundary Value Analysis','Medium','For an input range 18 to 60, which set is the best boundary test?','18, 60','17, 18, 19, 59, 60, 61','20, 40, 50','0, 100',1,'Test just below, on and just above each boundary.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Equivalence Partitioning','Medium','Equivalence partitioning reduces test cases by:','Testing every value','Testing one value from each class','Skipping invalid input','Testing only the maximum',1,'One representative per class is enough.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Smoke and Sanity Testing','Easy','A quick check of a new build''s critical functions is:','Regression testing','Smoke testing','Load testing','Alpha testing',1,'Smoke testing checks build stability.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Regression Testing','Easy','Re-running tests after a code change to ensure old features still work is:','Smoke testing','Regression testing','Unit testing','Static testing',1,'That is regression testing.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Static Testing','Medium','Which is a static testing activity?','Running the program','Code review','Load test','Selenium script',1,'Reviews find defects without executing code.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Defect Life Cycle','Medium','A fixed defect that fails retesting becomes:','Closed','Reopened','Deferred','Rejected',1,'A failed retest reopens the defect.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Unit Testing','Easy','JUnit is used for:','Load testing','Unit testing of Java code','Browser automation','Database design',1,'JUnit is a Java unit testing framework.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'JMeter','Medium','Apache JMeter is mainly used for:','Performance and load testing','Static analysis','UI design','Code review',0,'JMeter generates load to measure performance.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'Selenium','Medium','Selenium automates:','Databases','Web browsers','Operating systems','Mobile hardware',1,'Selenium WebDriver controls web browsers.'),
((SELECT id FROM subjects WHERE slug='software-testing'),'White-box Testing','Medium','Branch coverage is a measure used in:','Black-box testing','White-box testing','Usability testing','UAT',1,'Coverage measures need knowledge of the code.'),
((SELECT id FROM subjects WHERE slug='technical-interview'),'Explaining Your Projects','Easy','When describing a project you should first explain:','Every line of code','The problem it solves','Your hobbies','The font used',1,'Start with the problem and your role.'),
((SELECT id FROM subjects WHERE slug='technical-interview'),'Coding Round Tips','Medium','Before writing code in an interview you should:','Start typing immediately','Clarify the problem and discuss the approach','Ask for the answer','Skip edge cases',1,'Clarify, plan and mention complexity first.'),
((SELECT id FROM subjects WHERE slug='hr-interview'),'Behavioural Questions and the STAR Method','Easy','STAR stands for:','Situation, Task, Action, Result','Skill, Time, Approach, Review','Story, Tone, Answer, Reply','Start, Think, Act, Report',0,'STAR is Situation, Task, Action, Result.'),
((SELECT id FROM subjects WHERE slug='hr-interview'),'Tell Me About Yourself','Easy','A good self-introduction should be around:','10 seconds','Under two minutes and job relevant','10 minutes','Only personal hobbies',1,'Keep it short and relevant.'),
((SELECT id FROM subjects WHERE slug='company-placement'),'How to Use These Guides','Easy','Where should you confirm the current hiring pattern of a company?','Social media rumours','The official careers page or placement cell','Old forum posts','Guess',1,'Patterns change, so use official sources.'),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Synonyms','Easy','Choose the synonym of "Rapid".','Slow','Quick','Weak','Dull',1,'Rapid means quick.'),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Antonyms','Easy','Choose the antonym of "Ancient".','Old','Modern','Historic','Aged',1,'Modern is the opposite of ancient.'),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Grammar','Medium','Choose the correct sentence.','Each of the students have a book.','Each of the students has a book.','Each of the student have a book.','Each students has a book.',1,'"Each" takes a singular verb.'),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Error Detection','Medium','Find the error: "He don''t like coffee."','He','don''t','like','coffee',1,'It should be "doesn''t".'),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Vocabulary','Easy','"Candid" most nearly means:','Frank','Secretive','Angry','Lazy',0,'Candid means open and honest.'),
((SELECT id FROM subjects WHERE slug='verbal-ability'),'Sentence Correction','Medium','Choose the correct form: "She has been working here ___ 2019."','for','since','from','by',1,'"Since" is used with a point in time.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Alphabet Series','Easy','What is the opposite letter of D in the alphabet?','W','X','V','C',1,'D is position 4, opposite is 27 - 4 = 23, which is W.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Medium','What is the angle between the hands at 3:00?','60 degrees','90 degrees','120 degrees','180 degrees',1,'30 x 3 = 90 degrees.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Blood Relations','Medium','A''s mother is B''s sister. How is B related to A?','Aunt','Mother','Sister','Cousin',0,'B is the sister of A''s mother, so B is A''s maternal aunt.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Directions','Medium','A man walks 3 km north, then 4 km east. How far is he from the start?','7 km','5 km','1 km','12 km',1,'The distance is sqrt(3^2 + 4^2) = 5 km.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Calendars','Medium','How many odd days are in an ordinary year?','0','1','2','7',1,'365 = 52 weeks + 1 day.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Syllogisms','Medium','All cats are animals. All animals are living. Conclusion: All cats are living. Is it true?','Definitely true','Definitely false','Cannot be determined','Partly true',0,'The conclusion follows from the two statements.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Number System','Easy','Which number is divisible by 9?','1234','2349','4571','8802',1,'2+3+4+9 = 18, divisible by 9.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Number System','Medium','The HCF of two numbers is 4 and their LCM is 48. If one number is 12, the other is:','16','24','36','48',0,'HCF x LCM = product, so 4 x 48 / 12 = 16.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Medium','A value rises by 20% and then falls by 20%. The net change is:','0%','4% decrease','4% increase','2% decrease',1,'20 - 20 - 400/100 = -4%.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Average','Medium','A car goes at 40 km/h and returns the same distance at 60 km/h. Average speed is:','50 km/h','48 km/h','45 km/h','52 km/h',1,'2 x 40 x 60 / 100 = 48 km/h.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Probability','Easy','Probability of getting an even number on a fair die:','1/6','1/3','1/2','2/3',2,'Three even outcomes out of six.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Permutation and Combination','Medium','In how many ways can 3 people be arranged in a row?','3','6','9','12',1,'3! = 6.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Profit and Loss','Medium','An item bought for 500 is sold at 20% profit. Selling price is:','550','600','620','650',1,'500 x 1.2 = 600.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Pipes and Cisterns','Hard','A fills a tank in 6 hours and B empties it in 12 hours. Together they fill it in:','8 hours','12 hours','10 hours','9 hours',1,'Net rate = 1/6 - 1/12 = 1/12 per hour.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Easy','What is 15% of 240?','26','56','46','36',3,'15/100 x 240 = 36.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Easy','What is 35% of 400?','140','160','130','150',0,'35/100 x 400 = 140.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Easy','What is 12% of 150?','18','28','8','38',0,'12/100 x 150 = 18.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Easy','What is 25% of 360?','110','80','90','100',2,'25/100 x 360 = 90.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Easy','What is 45% of 520?','224','254','244','234',3,'45/100 x 520 = 234.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Percentages','Easy','What is 8% of 250?','10','30','20','40',2,'8/100 x 250 = 20.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Profit and Loss','Easy','An article costs 800 and is sold at 25% profit. What is the selling price?','1100','1050','1000','960',2,'SP = 800 x 125/100 = 1000.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Profit and Loss','Easy','An article costs 1200 and is sold at 15% profit. What is the selling price?','1380','1480','1430','1340',0,'SP = 1200 x 115/100 = 1380.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Profit and Loss','Easy','An article costs 640 and is sold at 25% profit. What is the selling price?','850','800','760','900',1,'SP = 640 x 125/100 = 800.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Profit and Loss','Easy','An article costs 2500 and is sold at 12% profit. What is the selling price?','2900','2850','2800','2760',2,'SP = 2500 x 112/100 = 2800.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Simple Interest','Easy','Find the simple interest on 5000 at 8% per annum for 3 years.','1500','1200','1300','1050',1,'SI = 5000 x 8 x 3 / 100 = 1200.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Simple Interest','Easy','Find the simple interest on 12000 at 5% per annum for 2 years.','1500','1300','1200','1050',2,'SI = 12000 x 5 x 2 / 100 = 1200.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Simple Interest','Easy','Find the simple interest on 7500 at 6% per annum for 4 years.','1800','2100','1900','1650',0,'SI = 7500 x 6 x 4 / 100 = 1800.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Simple Interest','Easy','Find the simple interest on 20000 at 7% per annum for 2 years.','3100','2650','2900','2800',3,'SI = 20000 x 7 x 2 / 100 = 2800.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Compound Interest','Medium','Find the compound interest on 10000 at 10% per annum for 2 years, compounded yearly.','2300','2200','2000','2100',3,'A = 10000 x (1+10/100)^2 = 12100; CI = 12100 - 10000 = 2100.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Compound Interest','Medium','Find the compound interest on 20000 at 10% per annum for 2 years, compounded yearly.','4200','4100','4300','4400',0,'A = 20000 x (1+10/100)^2 = 24200; CI = 24200 - 20000 = 4200.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Compound Interest','Medium','Find the compound interest on 5000 at 20% per annum for 2 years, compounded yearly.','2200','2100','2300','2400',0,'A = 5000 x (1+20/100)^2 = 7200; CI = 7200 - 5000 = 2200.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Compound Interest','Medium','Find the compound interest on 40000 at 5% per annum for 2 years, compounded yearly.','4000','4300','4200','4100',3,'A = 40000 x (1+5/100)^2 = 44100; CI = 44100 - 40000 = 4100.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Time and Work','Medium','A can complete a job in 12 days and B in 24 days. In how many days will they finish it together?','9','7','8','10',2,'Together = (12 x 24)/(12+24) = 8 days.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Time and Work','Medium','A can complete a job in 10 days and B in 15 days. In how many days will they finish it together?','5','6','8','7',1,'Together = (10 x 15)/(10+15) = 6 days.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Time and Work','Medium','A can complete a job in 20 days and B in 30 days. In how many days will they finish it together?','14','11','12','13',2,'Together = (20 x 30)/(20+30) = 12 days.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Time and Work','Medium','A can complete a job in 15 days and B in 10 days. In how many days will they finish it together?','6','8','5','7',0,'Together = (15 x 10)/(15+10) = 6 days.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Time and Work','Medium','A can complete a job in 6 days and B in 3 days. In how many days will they finish it together?','2','4','3','1',0,'Together = (6 x 3)/(6+3) = 2 days.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Time and Work','Medium','A can complete a job in 30 days and B in 45 days. In how many days will they finish it together?','18','20','19','17',0,'Together = (30 x 45)/(30+45) = 18 days.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Problems on Trains','Medium','A train 150 m long runs at 54 km/h. How many seconds does it take to cross a pole?','8','10','12','14',1,'Speed = 54 x 5/18 m/s, so time = 150 / (54 x 5/18) = 10 s.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Problems on Trains','Medium','A train 200 m long runs at 72 km/h. How many seconds does it take to cross a pole?','14','10','12','8',1,'Speed = 72 x 5/18 m/s, so time = 200 / (72 x 5/18) = 10 s.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Problems on Trains','Medium','A train 120 m long runs at 36 km/h. How many seconds does it take to cross a pole?','10','14','16','12',3,'Speed = 36 x 5/18 m/s, so time = 120 / (36 x 5/18) = 12 s.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Problems on Trains','Medium','A train 300 m long runs at 90 km/h. How many seconds does it take to cross a pole?','10','12','14','16',1,'Speed = 90 x 5/18 m/s, so time = 300 / (90 x 5/18) = 12 s.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Speed, Time and Distance','Easy','A vehicle covers 180 km in 3 hours. What is its average speed in km/h?','60','65','70','55',0,'Speed = 180/3 = 60 km/h.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Speed, Time and Distance','Easy','A vehicle covers 240 km in 4 hours. What is its average speed in km/h?','60','65','55','70',0,'Speed = 240/4 = 60 km/h.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Speed, Time and Distance','Easy','A vehicle covers 300 km in 5 hours. What is its average speed in km/h?','65','60','55','70',1,'Speed = 300/5 = 60 km/h.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Speed, Time and Distance','Easy','A vehicle covers 150 km in 2 hours. What is its average speed in km/h?','75','85','80','70',0,'Speed = 150/2 = 75 km/h.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Average','Easy','Find the average of 12, 18, 24, 30, 36.','28','22','26','24',3,'Sum = 120, count = 5, average = 24.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Average','Easy','Find the average of 45, 55, 65, 75.','58','62','60','64',2,'Sum = 240, count = 4, average = 60.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Average','Easy','Find the average of 8, 12, 16, 20, 24, 28.','16','20','18','22',2,'Sum = 108, count = 6, average = 18.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ratio and Proportion','Medium','Divide 360 in the ratio 4:5. What is the smaller share?','150','160','170','180',1,'Parts = 9; smaller share = 360 x 4/9 = 160.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ratio and Proportion','Medium','Divide 450 in the ratio 2:3. What is the smaller share?','180','200','170','190',0,'Parts = 5; smaller share = 450 x 2/5 = 180.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ratio and Proportion','Medium','Divide 840 in the ratio 3:4. What is the smaller share?','350','360','380','370',1,'Parts = 7; smaller share = 840 x 3/7 = 360.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ratio and Proportion','Medium','Divide 600 in the ratio 7:8. What is the smaller share?','270','290','300','280',3,'Parts = 15; smaller share = 600 x 7/15 = 280.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ages','Medium','A father is 3 times as old as his son. The sum of their ages is 48 years. What is the son''s age?','14','15','10','12',3,'Son = x, father = 3x, so 4x = 48 and x = 12.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ages','Medium','A father is 4 times as old as his son. The sum of their ages is 60 years. What is the son''s age?','15','10','12','14',2,'Son = x, father = 4x, so 5x = 60 and x = 12.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ages','Medium','A father is 4 times as old as his son. The sum of their ages is 40 years. What is the son''s age?','8','10','11','6',0,'Son = x, father = 4x, so 5x = 40 and x = 8.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Ages','Medium','A father is 3 times as old as his son. The sum of their ages is 72 years. What is the son''s age?','16','21','18','20',2,'Son = x, father = 3x, so 4x = 72 and x = 18.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Permutation and Combination','Hard','In how many ways can 2 members be chosen from 5 people?','12','10','9','15',1,'C(5,2) = 5!/(2! x 3!) = 10.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Permutation and Combination','Hard','In how many ways can 3 members be chosen from 6 people?','19','20','25','22',1,'C(6,3) = 6!/(3! x 3!) = 20.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Permutation and Combination','Hard','In how many ways can 2 members be chosen from 7 people?','26','23','21','20',2,'C(7,2) = 7!/(2! x 5!) = 21.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Permutation and Combination','Hard','In how many ways can 3 members be chosen from 8 people?','55','61','56','58',2,'C(8,3) = 8!/(3! x 5!) = 56.'),
((SELECT id FROM subjects WHERE slug='aptitude'),'Permutation and Combination','Hard','In how many ways can 2 members be chosen from 10 people?','44','45','47','50',1,'C(10,2) = 10!/(2! x 8!) = 45.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Medium','What is the smaller angle between the clock hands at 2:00?','30','60','120','90',1,'30 x 2 = 60 degrees; smaller angle = 60 degrees.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Medium','What is the smaller angle between the clock hands at 4:00?','90','180','150','120',3,'30 x 4 = 120 degrees; smaller angle = 120 degrees.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Medium','What is the smaller angle between the clock hands at 5:00?','210','120','180','150',3,'30 x 5 = 150 degrees; smaller angle = 150 degrees.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Medium','What is the smaller angle between the clock hands at 8:00?','90','150','180','120',3,'30 x 8 = 240 degrees; smaller angle = 120 degrees.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Medium','What is the smaller angle between the clock hands at 9:00?','90','120','150','60',0,'30 x 9 = 270 degrees; smaller angle = 90 degrees.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Clocks','Medium','What is the smaller angle between the clock hands at 10:00?','30','60','90','120',1,'30 x 10 = 300 degrees; smaller angle = 60 degrees.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Easy','Find the next number: 3, 7, 11, 15, 19, ?','22','23','24','25',1,'The common difference is 4, so the next term is 19 + 4 = 23.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Easy','Find the next number: 5, 11, 17, 23, 29, ?','37','35','34','36',1,'The common difference is 6, so the next term is 29 + 6 = 35.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Easy','Find the next number: 2, 9, 16, 23, 30, ?','37','38','36','39',0,'The common difference is 7, so the next term is 30 + 7 = 37.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Easy','Find the next number: 10, 15, 20, 25, 30, ?','36','35','34','37',1,'The common difference is 5, so the next term is 30 + 5 = 35.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Easy','Find the next number: 7, 16, 25, 34, 43, ?','54','53','51','52',3,'The common difference is 9, so the next term is 43 + 9 = 52.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Medium','Find the next number: 2, 4, 8, 16, 32, ?','66','62','128','64',3,'Each term is multiplied by 2, so the next term is 64.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Medium','Find the next number: 3, 9, 27, 81, 243, ?','732','1458','726','729',3,'Each term is multiplied by 3, so the next term is 729.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Medium','Find the next number: 1, 4, 16, 64, 256, ?','1028','1024','1020','2048',1,'Each term is multiplied by 4, so the next term is 1024.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Number Series','Medium','Find the next number: 5, 10, 20, 40, 80, ?','162','160','158','320',1,'Each term is multiplied by 2, so the next term is 160.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Alphabet Series','Easy','What is the opposite letter of B in the alphabet (A and Z are opposite)?','A','Y','X','Z',1,'B is at position 2; the opposite letter is at 27 - 2 = 25, which is Y.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Alphabet Series','Easy','What is the opposite letter of F in the alphabet (A and Z are opposite)?','W','T','U','V',2,'F is at position 6; the opposite letter is at 27 - 6 = 21, which is U.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Alphabet Series','Easy','What is the opposite letter of K in the alphabet (A and Z are opposite)?','P','O','Q','R',0,'K is at position 11; the opposite letter is at 27 - 11 = 16, which is P.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Alphabet Series','Easy','What is the opposite letter of M in the alphabet (A and Z are opposite)?','M','O','N','P',2,'M is at position 13; the opposite letter is at 27 - 13 = 14, which is N.'),
((SELECT id FROM subjects WHERE slug='logical-reasoning'),'Alphabet Series','Easy','What is the opposite letter of P in the alphabet (A and Z are opposite)?','M','L','K','J',2,'P is at position 16; the opposite letter is at 27 - 16 = 11, which is K.');

INSERT INTO coding_problems (title,description,difficulty,starter_code,sample_input,sample_output,test_cases) VALUES
('Sum of Two Numbers','Read two integers from one line and print their sum.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt();
        int b = sc.nextInt();
        // TODO: print a + b
    }
}
','3 4','7','[{"input": "3 4", "output": "7"}, {"input": "-5 12", "output": "7"}, {"input": "1000 2000", "output": "3000"}, {"input": "0 0", "output": "0"}]'),
('Even or Odd','Read an integer n. Print EVEN if it is even, otherwise print ODD.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        // TODO: print EVEN or ODD
    }
}
','7','ODD','[{"input": "7", "output": "ODD"}, {"input": "10", "output": "EVEN"}, {"input": "0", "output": "EVEN"}, {"input": "-3", "output": "ODD"}]'),
('Factorial','Read n (0 <= n <= 20). Print n! as a number.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long result = 1;
        // TODO: compute n!
        System.out.println(result);
    }
}
','5','120','[{"input": "5", "output": "120"}, {"input": "0", "output": "1"}, {"input": "1", "output": "1"}, {"input": "10", "output": "3628800"}, {"input": "20", "output": "2432902008176640000"}]'),
('Reverse a String','Read a single word and print it reversed.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        // TODO: print the reversed string
    }
}
','hello','olleh','[{"input": "hello", "output": "olleh"}, {"input": "a", "output": "a"}, {"input": "racecar", "output": "racecar"}, {"input": "CuriousFreaks", "output": "skaerFsuoiruC"}]'),
('Palindrome Check','Read a word. Print YES if it reads the same forwards and backwards, otherwise NO.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        // TODO: print YES or NO
    }
}
','madam','YES','[{"input": "madam", "output": "YES"}, {"input": "hello", "output": "NO"}, {"input": "a", "output": "YES"}, {"input": "noon", "output": "YES"}, {"input": "abca", "output": "NO"}]'),
('Nth Fibonacci Number','Read n (1 <= n <= 40). Print the nth Fibonacci number where F(1)=1 and F(2)=1.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        // TODO: print F(n)
    }
}
','6','8','[{"input": "1", "output": "1"}, {"input": "2", "output": "1"}, {"input": "6", "output": "8"}, {"input": "10", "output": "55"}, {"input": "40", "output": "102334155"}]'),
('Prime Check','Read n. Print YES if n is a prime number, otherwise NO.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        // TODO: print YES or NO
    }
}
','13','YES','[{"input": "13", "output": "YES"}, {"input": "1", "output": "NO"}, {"input": "2", "output": "YES"}, {"input": "15", "output": "NO"}, {"input": "97", "output": "YES"}, {"input": "100", "output": "NO"}]'),
('Largest in Array','The first line has n, the second line has n integers. Print the largest.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        // TODO: print the maximum
    }
}
','5
3 9 2 7 4','9','[{"input": "5\\n3 9 2 7 4", "output": "9"}, {"input": "3\\n-5 -2 -9", "output": "-2"}, {"input": "1\\n42", "output": "42"}, {"input": "4\\n1 1 1 1", "output": "1"}]'),
('Count Vowels','Read a word and print how many vowels (a, e, i, o, u, in either case) it contains.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        // TODO: count vowels
    }
}
','education','5','[{"input": "education", "output": "5"}, {"input": "rhythm", "output": "0"}, {"input": "AEIOU", "output": "5"}, {"input": "Java", "output": "2"}]'),
('FizzBuzz','Read n. For each number from 1 to n print Fizz if divisible by 3, Buzz if divisible by 5, FizzBuzz if divisible by both, otherwise the number. One per line.','Easy','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        // TODO: print the FizzBuzz sequence
    }
}
','5','1
2
Fizz
4
Buzz','[{"input": "5", "output": "1\\n2\\nFizz\\n4\\nBuzz"}, {"input": "15", "output": "1\\n2\\nFizz\\n4\\nBuzz\\nFizz\\n7\\n8\\nFizz\\nBuzz\\n11\\nFizz\\n13\\n14\\nFizzBuzz"}, {"input": "1", "output": "1"}]'),
('Second Largest Element','The first line has n (n >= 2), the second has n integers. Print the second largest distinct value (it is guaranteed to exist).','Medium','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        // TODO: print the second largest distinct value
    }
}
','5
4 9 9 2 7','7','[{"input": "5\\n4 9 9 2 7", "output": "7"}, {"input": "2\\n1 2", "output": "1"}, {"input": "4\\n10 20 30 40", "output": "30"}, {"input": "3\\n5 5 3", "output": "3"}]'),
('Valid Parentheses','Read a string made of the characters ()[]{} . Print YES if the brackets are balanced, otherwise NO.','Medium','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        // TODO: print YES or NO
    }
}
','{[()]}','YES','[{"input": "{[()]}", "output": "YES"}, {"input": "(]", "output": "NO"}, {"input": "((", "output": "NO"}, {"input": "()[]{}", "output": "YES"}, {"input": "([)]", "output": "NO"}]'),
('Maximum Subarray Sum','The first line has n, the second has n integers. Print the largest sum of a contiguous subarray.','Medium','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        // TODO: print the maximum subarray sum
    }
}
','5
-2 1 -3 4 -1','4','[{"input": "5\\n-2 1 -3 4 -1", "output": "4"}, {"input": "3\\n1 2 3", "output": "6"}, {"input": "3\\n-5 -1 -8", "output": "-1"}, {"input": "5\\n5 -2 5 -10 7", "output": "8"}]'),
('Longest Increasing Subsequence','The first line has n, the second has n integers. Print the length of the longest strictly increasing subsequence.','Hard','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        // TODO: print the LIS length
    }
}
','6
10 9 2 5 3 7','3','[{"input": "6\\n10 9 2 5 3 7", "output": "3"}, {"input": "4\\n1 2 3 4", "output": "4"}, {"input": "5\\n5 4 3 2 1", "output": "1"}, {"input": "10\\n0 8 4 12 2 10 6 14 1 9", "output": "4"}]'),
('Minimum Coins','The first line has the number of coin types k and the amount, the second has the k coin values. Print the minimum number of coins needed to make the amount, or -1 if impossible.','Hard','import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int k = sc.nextInt();
        int amount = sc.nextInt();
        int[] coins = new int[k];
        for (int i = 0; i < k; i++) coins[i] = sc.nextInt();
        // TODO: print the minimum number of coins or -1
    }
}
','3 11
1 2 5','3','[{"input": "3 11\\n1 2 5", "output": "3"}, {"input": "1 3\\n2", "output": "-1"}, {"input": "3 6\\n1 3 4", "output": "2"}, {"input": "2 20\\n5 10", "output": "2"}]');

INSERT INTO interview_questions (category,question,sample_answer) VALUES
('Technical','What is the difference between an abstract class and an interface in Java?','An abstract class can have state (fields), constructors and both abstract and concrete methods, and a class can extend only one. An interface defines a contract that many classes can implement; since Java 8 it can also have default methods. Use an abstract class for shared code in related classes and an interface for a capability that unrelated classes can offer.'),
('Java','What is the difference between JDK, JRE and JVM?','The JVM executes bytecode. The JRE is the JVM plus the standard libraries needed to run programs. The JDK is the JRE plus development tools such as the compiler (javac).'),
('Java','Why is String immutable in Java?','Immutability makes strings thread-safe, allows the string pool to share instances safely, makes hashCode caching possible and improves security for values such as file paths and class names.'),
('Java','Explain the difference between == and equals().','== compares references for objects (or values for primitives). equals() compares logical content when the class overrides it, as String does.'),
('Java','How does a HashMap work internally?','It computes the key''s hashCode to choose a bucket in an array. Entries with the same bucket are chained (a linked list or tree in recent Java versions). On lookup, the bucket is found by hash and keys are compared with equals().'),
('Java','What is the difference between ArrayList and LinkedList?','ArrayList uses a dynamic array so random access is O(1) but inserting in the middle is O(n). LinkedList uses nodes so insertion and deletion at known positions are O(1) but access by index is O(n).'),
('Java','What is the difference between checked and unchecked exceptions?','Checked exceptions (such as IOException) are verified at compile time and must be handled or declared. Unchecked exceptions (RuntimeException subclasses such as NullPointerException) occur at run time and need not be declared.'),
('SQL','What is the difference between DELETE, TRUNCATE and DROP?','DELETE removes selected rows and can be rolled back. TRUNCATE removes all rows quickly and keeps the table structure. DROP removes the whole table including its structure.'),
('SQL','What is the difference between WHERE and HAVING?','WHERE filters rows before grouping and cannot use aggregate functions. HAVING filters groups after GROUP BY and can use aggregates.'),
('SQL','How do you find the second highest salary?','SELECT MAX(salary) FROM employees WHERE salary < (SELECT MAX(salary) FROM employees); An alternative is ORDER BY salary DESC LIMIT 1 OFFSET 1 (use DISTINCT if duplicates are possible).'),
('SQL','What is normalization and why is it used?','Normalization organises tables to reduce redundancy and avoid update, insert and delete anomalies. Common forms are 1NF, 2NF, 3NF and BCNF. Sometimes tables are denormalised on purpose for read performance.'),
('SQL','Explain ACID properties.','Atomicity: a transaction is all or nothing. Consistency: it moves the database from one valid state to another. Isolation: concurrent transactions do not interfere. Durability: committed changes persist even after a crash.'),
('Technical','What is the difference between a process and a thread?','A process is an independent program in execution with its own memory. A thread is a lightweight unit within a process that shares the process''s memory and resources, so creating and switching threads is cheaper.'),
('Technical','What are the four conditions for a deadlock?','Mutual exclusion, hold and wait, no preemption and circular wait. All four must hold at the same time.'),
('Technical','Explain the OSI model briefly.','It divides networking into seven layers: Physical, Data Link, Network, Transport, Session, Presentation and Application. Each layer provides services to the layer above and uses the layer below.'),
('Technical','What happens when you type a URL in a browser and press Enter?','The browser resolves the domain through DNS, opens a TCP connection (and TLS for HTTPS) to the server, sends an HTTP request, receives the response and renders the page.'),
('Technical','Explain the four pillars of OOP with examples.','Encapsulation: private data with public methods (a BankAccount balance). Inheritance: a class reuses another (Dog extends Animal). Polymorphism: the same call behaves differently (overriding area()). Abstraction: hiding details behind an interface (a Payment interface).'),
('Technical','What is the time complexity of common sorting algorithms?','Bubble, selection and insertion sort: O(n^2) in the worst case. Merge sort: O(n log n). Quick sort: O(n log n) on average, O(n^2) worst case. Heap sort: O(n log n).'),
('Technical','What is the difference between stack and queue?','A stack is LIFO (last in, first out) with push and pop at one end. A queue is FIFO (first in, first out) with insertion at the rear and removal at the front.'),
('Technical','What is a REST API?','A REST API exposes resources over HTTP using methods such as GET, POST, PUT and DELETE, usually exchanging JSON. It is stateless: each request carries all the information needed.'),
('HR','Tell me about yourself.','Sample: "I am a final-year computer science student. I enjoy building web applications; my main project is a learning platform using Java, Spring Boot and MySQL. I am strong in problem solving and I am looking for a software role where I can learn and contribute to real products."'),
('HR','What are your strengths?','Sample: "I learn quickly and I am consistent. For example, I improved my Java skills by solving one problem daily for three months and then built a project using what I learned."'),
('HR','What is your weakness?','Sample: "I used to hesitate to speak in team discussions. I now prepare my points in advance and have presented in two seminars, which has improved my confidence."'),
('HR','Why should we hire you?','Sample: "I have the fundamentals for this role, I have built projects that show I can deliver, and I adapt quickly to new tools. I will take responsibility for my work and keep learning."'),
('HR','Where do you see yourself in five years?','Sample: "I see myself as a skilled engineer who has contributed to important projects and is ready to take more responsibility, ideally growing within this company."'),
('HR','Describe a conflict in a team and how you handled it.','Use STAR. Sample: "In our project team two members disagreed on the database design (Situation). I was responsible for the final module (Task). I suggested comparing both designs on query examples and we chose the one that fit the requirements (Action). We finished on time and learned to decide with evidence (Result)."'),
('HR','Are you willing to relocate or work in shifts?','Sample: "Yes. I am flexible about location and timing, and I see it as a chance to learn from different teams."'),
('HR','Do you have any questions for us?','Always ask one or two: "What does the training programme look like for freshers?" or "What kind of projects would I work on in the first year?" Avoid asking only about salary or leave.'),
('Aptitude','A train 150 m long passes a pole in 10 seconds. What is its speed in km/h?','Speed = 150 / 10 = 15 m/s. Convert to km/h: 15 x 18 / 5 = 54 km/h.'),
('Aptitude','A and B can finish a job in 12 and 24 days. In how many days together?','Together = (12 x 24) / (12 + 24) = 288 / 36 = 8 days.'),
('Aptitude','What is the compound interest on 10,000 at 10% per year for 2 years?','Amount = 10000 x 1.1 x 1.1 = 12100, so the compound interest is 2100.'),
('Aptitude','What is the angle between the hour and minute hand at 4:30?','Angle = |30 x 4 - 5.5 x 30| = |120 - 165| = 45 degrees.'),
('Common','What do you know about our company?','Research the company''s business, products, recent news and values before the interview. Mention two facts and connect them to why you want to work there. Do not claim anything you are not sure about.'),
('Common','Explain your final-year project.','Describe the problem, the users, your architecture and technologies, your own contribution, one technical challenge with how you solved it, and what you would improve. Practise a two-minute version.'),
('Common','What is your biggest achievement?','Pick a real achievement with measurable results, such as winning a hackathon or finishing a project, and explain the effort and what you learned.'),
('Common','Why do you want to join the IT industry?','Talk about your interest in solving problems with technology, a specific experience that motivated you (a project or course) and your willingness to keep learning.');
