USE ITI_Exam_DB;
GO

/* ============================================================
   Extra question seed: C#, Web Fundamentals, Data Structures, Networking Basics
   Run it AFTER ITI_Exam_Seed.sql (and after ITI_Exam_Question_Seed.sql).
   50 questions per course (30 MCQ + 20 True/False), 25 per topic.

   The courses are found with a LIKE pattern (see @C below), so you do not have to
   know their exact names. If a pattern matches no course, or more than one,
   the script stops with error 50593: check  SELECT Course_ID, Course_Name FROM Course
   and fix the pattern.
   The topics of these courses are created here if they do not exist yet.
   ============================================================ */
SET NOCOUNT ON;
BEGIN TRY
    BEGIN TRAN;

    IF EXISTS (SELECT 1 FROM Question WHERE Question_Text = N'Which keyword declares a local variable whose type is inferred by the compiler?')
        THROW 50594, 'This extra seed was already loaded.', 1;

    /* ---------- Find the 4 courses ---------- */
    DECLARE @C TABLE (Label NVARCHAR(100), Pattern NVARCHAR(100), Course_ID INT);
    INSERT INTO @C (Label, Pattern)
    VALUES
            (N'C#', N'%C#%'),
            (N'Web Fundamentals', N'%Web%'),
            (N'Data Structures', N'%Data Structures%'),
            (N'Networking Basics', N'%Network%');

    IF EXISTS (SELECT 1 FROM @C c WHERE (SELECT COUNT(*) FROM Course x WHERE x.Course_Name LIKE c.Pattern) <> 1)
        THROW 50593, 'A course was not found (or matched more than one course). Check the patterns in @C against the Course table.', 1;

    UPDATE c SET Course_ID = (SELECT x.Course_ID FROM Course x WHERE x.Course_Name LIKE c.Pattern)
    FROM @C c;

    DECLARE @FirstNewQ INT = ISNULL((SELECT MAX(Question_ID) FROM Question), 0);
    DECLARE @Q  TABLE (Question_Text NVARCHAR(1000), Grade INT, Type_Name NVARCHAR(50), Course_Name NVARCHAR(100), Topic_Name NVARCHAR(150));
    DECLARE @Ch TABLE (Question_Text NVARCHAR(1000), Choice_Text NVARCHAR(500));
    DECLARE @MA TABLE (Question_Text NVARCHAR(1000), Correct_Choice NVARCHAR(500));

    /* ============================================================
       0. Topic (only the missing ones)
       ============================================================ */
    INSERT INTO Topic (Topic_Name, Course_ID)
    SELECT v.Topic_Name, c.Course_ID
    FROM (VALUES
            (N'C#', N'C# Basics'),
            (N'C#', N'OOP in C#'),
            (N'Web Fundamentals', N'HTML and CSS'),
            (N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Data Structures', N'Linear Data Structures'),
            (N'Data Structures', N'Trees and Hashing'),
            (N'Networking Basics', N'Network Models and Protocols'),
            (N'Networking Basics', N'IP Addressing and Devices')
         ) AS v (Label, Topic_Name)
    JOIN @C c ON c.Label = v.Label
    WHERE NOT EXISTS (SELECT 1 FROM Topic x WHERE x.Course_ID = c.Course_ID AND x.Topic_Name = v.Topic_Name);

    /* ============================================================
       1. Question
       ============================================================ */
    INSERT INTO @Q (Question_Text, Grade, Type_Name, Course_Name, Topic_Name)
    VALUES
            -- C# / C# Basics
            (N'Which keyword declares a local variable whose type is inferred by the compiler?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which data type stores true or false values in C#?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'What is the result of 17 % 5 in C#?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which loop is guaranteed to execute its body at least once?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which method is the entry point of a C# console application?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which keyword immediately exits the loop that contains it?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'What does int.Parse("123") do?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which statement correctly declares an array of 5 integers?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which data type is used to store a sequence of characters such as a name?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which operator checks whether two values are equal in C#?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'What is the default value of an int field in a class?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which keyword declares a constant whose value cannot change?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'What does Console.WriteLine do?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'Which block is used to handle an exception thrown inside a try block?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'What is the result of 5 / 2 when both operands are of type int?', 2, N'MCQ', N'C#', N'C# Basics'),
            (N'C# is a case-sensitive language.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'A local variable can be read before it is assigned any value.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'Strings in C# are immutable.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'The foreach loop can be used to iterate over the elements of an array.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'In C#, a single = sign is used to compare two values.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'In C#, the file name must always match the name of the public class inside it.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'The switch statement can be used with string values.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'An int variable can store the value 3.5.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'A finally block runs whether or not an exception was thrown.', 1, N'True/False', N'C#', N'C# Basics'),
            (N'Arrays in C# have a fixed size after they are created.', 1, N'True/False', N'C#', N'C# Basics'),
            -- C# / OOP in C#
            (N'Which keyword creates an object from a class?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which symbol is used to make a class inherit from another class in C#?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which access modifier makes a member visible only inside its own class?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which keyword lets a derived class provide its own version of a base class method that was marked as overridable?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which keyword marks a base class method so that derived classes can override it?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'What is a constructor?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which kind of class cannot be instantiated and is designed to be inherited from?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which keyword prevents a class from being used as a base class?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'What does encapsulation mean?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which feature allows several methods with the same name but different parameters in one class?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'From how many base classes can a C# class directly inherit?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which keyword refers to the base class from inside a derived class?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which construct defines a contract of members that implementing classes must provide?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'What is a property in C#?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'Which keyword refers to the current instance of a class?', 2, N'MCQ', N'C#', N'OOP in C#'),
            (N'A class can implement more than one interface.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'An abstract class can contain both abstract and non-abstract methods.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'A private member of a base class can be accessed directly from a derived class.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'A constructor has the same name as its class.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'A constructor can have a return type such as int.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'An object is an instance of a class.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'Static members belong to the class itself rather than to a specific object.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'A struct in C# is a reference type.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'Polymorphism lets a base class variable refer to an object of a derived class.', 1, N'True/False', N'C#', N'OOP in C#'),
            (N'An interface can be instantiated directly with the new keyword.', 1, N'True/False', N'C#', N'OOP in C#'),
            -- Web Fundamentals / HTML and CSS
            (N'Which HTML tag creates a hyperlink?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which HTML tag defines the largest heading?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which HTML tag creates an unordered (bulleted) list?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which attribute provides alternative text for an image?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which CSS property changes the color of text?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which CSS selector targets the element with id="main"?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which CSS selector targets all elements that have class="card"?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which CSS property creates space between an element''s content and its border?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which CSS property creates space outside an element''s border?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which tag is the root element of an HTML page?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which tag creates a table row?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which HTML5 element is intended for a block of main navigation links?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'How do you write a comment in CSS?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which CSS display value turns an element into a flexible box container for its children?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'Which tag is used to insert an image in an HTML page?', 2, N'MCQ', N'Web Fundamentals', N'HTML and CSS'),
            (N'The <br> tag inserts a line break.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'HTML tags only work if they are written in lowercase.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'The value of an id attribute should be unique within a single HTML page.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'CSS stands for Cascading Style Sheets.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'The content of the <head> element is displayed in the main area of the browser window.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'An external CSS file is linked to a page using the <link> tag.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'In the CSS box model, the total space an element takes can include padding and border in addition to its content.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'The <div> element is an inline element by default.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'HTML attributes are written inside the opening tag.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            (N'Every HTML element requires a closing tag, including <br> and <img>.', 1, N'True/False', N'Web Fundamentals', N'HTML and CSS'),
            -- Web Fundamentals / JavaScript and HTTP
            (N'Which keyword declares a block-scoped variable that can be reassigned in JavaScript?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'What does the === operator do in JavaScript?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which array method adds an element to the end of the array?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which HTTP method is normally used to retrieve data from a server?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'What does the HTTP status code 404 mean?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which family of HTTP status codes indicates a successful request?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which HTTP method is typically used to create a new resource by sending data in the request body?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which function converts a JSON string into a JavaScript object?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which method selects an element from the page by its id?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'What does HTTPS add compared with HTTP?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'What does typeof "hello" return in JavaScript?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which event fires when the user clicks an element?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which keyword defines a function in classic JavaScript syntax?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Which status code is the standard "OK" response of an HTTP server?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'What do the headers of an HTTP request contain?', 2, N'MCQ', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'JavaScript and Java are the same language.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'JSON is a text-based format for exchanging data.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'An HTTP GET request normally sends its data in the request body.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'A variable declared with const cannot be reassigned.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'JavaScript can change the content of an HTML page after it has loaded.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'HTTP is a stateless protocol.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'Array indexes in JavaScript start from 1.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'The status code 500 indicates an error on the server side.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'The DOM represents an HTML page as a tree of objects that JavaScript can access.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            (N'In JavaScript, NaN === NaN evaluates to true.', 1, N'True/False', N'Web Fundamentals', N'JavaScript and HTTP'),
            -- Data Structures / Linear Data Structures
            (N'Which principle does a stack follow?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which principle does a queue follow?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which stack operation adds an element to the top?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which operation removes the front element of a queue?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'What is the time complexity of reading an array element by its index?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'What is the time complexity of searching for a value in an unsorted array?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'What does each node of a singly linked list contain?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which structure allows inserting at the beginning in O(1) time without shifting other elements?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which data structure is typically used to implement the undo feature of an editor?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which data structure is the best fit for a list of print jobs waiting in order of arrival?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'What does the peek operation do on a stack?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'What happens when you push an element onto a full fixed-size stack?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'What happens when you pop from an empty stack?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which kind of linked list has its last node pointing back to the first node?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'Which is an advantage of arrays over linked lists?', 2, N'MCQ', N'Data Structures', N'Linear Data Structures'),
            (N'An array stores its elements in contiguous memory locations.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'In a stack, elements can be removed directly from the middle.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'A queue adds new elements at the rear and removes elements from the front.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'Inserting an element in the middle of an array may require shifting other elements.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'A node of a doubly linked list stores references to both its previous and next nodes.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'The elements of a linked list can be accessed directly by index in O(1) time.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'The size of a static array can change after it is created.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'Recursive function calls use the call stack.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'The peek operation removes the top element of a stack.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            (N'A stack can be implemented using either an array or a linked list.', 1, N'True/False', N'Data Structures', N'Linear Data Structures'),
            -- Data Structures / Trees and Hashing
            (N'How many children can a node of a binary tree have at most?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'What is the top node of a tree called?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'What is a node with no children called?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'In a binary search tree, where are the values smaller than a node stored?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'Which traversal of a binary search tree visits the values in ascending order?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'In which order does a pre-order traversal visit the nodes?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'What is the average search time in a balanced binary search tree?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'Which data structure uses a hash function to map keys to positions?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'What is it called when two different keys map to the same position in a hash table?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'What is the average lookup time in a hash table with a good hash function?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'Which traversal visits the nodes of a tree level by level using a queue?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'How many edges does a tree with n nodes have?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'Which sorting algorithm repeatedly swaps adjacent elements that are in the wrong order?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'Which search algorithm requires the data to be sorted?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'What is the time complexity of binary search?', 2, N'MCQ', N'Data Structures', N'Trees and Hashing'),
            (N'In a binary search tree, the value of the left child is smaller than the value of its parent.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'A tree can contain cycles.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'Binary search can be applied to an unsorted array.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'Merge sort uses the divide and conquer approach.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'An in-order traversal of a binary search tree returns the values in descending order.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'A hash table can store key-value pairs.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'A tree with n nodes has exactly n edges.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'Every leaf node of a tree has no children.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'Bubble sort is generally faster than merge sort on large lists.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            (N'Keeping a binary search tree balanced keeps its height small.', 1, N'True/False', N'Data Structures', N'Trees and Hashing'),
            -- Networking Basics / Network Models and Protocols
            (N'How many layers does the OSI model have?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which OSI layer is responsible for routing packets between networks?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which protocol is used to load web pages in a browser?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which protocol translates domain names into IP addresses?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which protocol assigns IP addresses to devices automatically?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which transport protocol is connection-oriented and reliable?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which transport protocol is connectionless and does not guarantee delivery?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which protocol is used to send email from a client to a mail server?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'What is the default port number of HTTP?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'What is the default port number of HTTPS?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which OSI layer deals with MAC addresses?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which protocol is used for secure remote login to another computer?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which TCP/IP layer contains protocols such as HTTP, FTP and SMTP?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'Which protocol does the ping command use to test connectivity?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'What is the three-way handshake used for?', 2, N'MCQ', N'Networking Basics', N'Network Models and Protocols'),
            (N'TCP guarantees that data arrives in order.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'UDP establishes a connection with a handshake before it sends data.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'DNS translates domain names into IP addresses.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'HTTP sends the data in encrypted form by default.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'The OSI model has seven layers.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'FTP is used to transfer files between computers.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'The transport layer is responsible for the physical cabling of the network.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'SMTP is used for sending email.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'A port number identifies a specific application or service on a host.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            (N'ICMP is mainly used to carry the content of web pages.', 1, N'True/False', N'Networking Basics', N'Network Models and Protocols'),
            -- Networking Basics / IP Addressing and Devices
            (N'How many bits long is an IPv4 address?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'How many bits long is an IPv6 address?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'Which device connects different networks and forwards packets between them?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'Which device forwards frames inside a LAN using MAC addresses?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'What is the purpose of a subnet mask?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'How many usable host addresses does an IPv4 /24 network provide?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'Which of the following is a private IPv4 address?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'Which is the IPv4 loopback address?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'How many bits long is a MAC address?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'Which device sends the data it receives out of all its ports without filtering?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'What does a firewall do?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'What does NAT do?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'Which type of network covers a single building or campus?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'What is the default gateway?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'In which topology are all devices connected to one central device?', 2, N'MCQ', N'Networking Basics', N'IP Addressing and Devices'),
            (N'A MAC address identifies a network interface card.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'IPv6 addresses are 32 bits long.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'A switch learns MAC addresses so it can forward frames only to the correct port.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'The address 127.0.0.1 refers to the local computer.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'Two devices on the same network can use the same IP address at the same time without problems.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'A router connects different networks.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'A hub is smarter than a switch because it filters the traffic.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'A subnet mask of 255.255.255.0 is the same as /24.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'The default gateway is used to reach devices outside the local network.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices'),
            (N'A WAN usually covers a smaller area than a LAN.', 1, N'True/False', N'Networking Basics', N'IP Addressing and Devices')
    ;

    IF EXISTS (SELECT 1 FROM @Q GROUP BY Question_Text HAVING COUNT(*) > 1)
        THROW 50597, 'The same question text appears twice in this script.', 1;
    IF EXISTS (SELECT 1 FROM @Q v JOIN Question q ON q.Question_Text = v.Question_Text)
        THROW 50594, 'One of these questions already exists in the database.', 1;

    INSERT INTO Question (Question_Text, Grade, Type_ID, Topic_ID)
    SELECT v.Question_Text, v.Grade, qt.Type_ID, t.Topic_ID
    FROM @Q v
    JOIN @C            c  ON c.Label       = v.Course_Name
    JOIN Topic         t  ON t.Topic_Name  = v.Topic_Name AND t.Course_ID = c.Course_ID
    JOIN Question_Type qt ON qt.Type_Name  = v.Type_Name;

    /* ============================================================
       2. Choice
       ============================================================ */
    INSERT INTO @Ch (Question_Text, Choice_Text)
    VALUES
            -- C# / C# Basics
            (N'Which keyword declares a local variable whose type is inferred by the compiler?', N'def'),
            (N'Which keyword declares a local variable whose type is inferred by the compiler?', N'auto'),
            (N'Which keyword declares a local variable whose type is inferred by the compiler?', N'var'),
            (N'Which keyword declares a local variable whose type is inferred by the compiler?', N'let'),

            (N'Which data type stores true or false values in C#?', N'bit'),
            (N'Which data type stores true or false values in C#?', N'flag'),
            (N'Which data type stores true or false values in C#?', N'byte'),
            (N'Which data type stores true or false values in C#?', N'bool'),

            (N'What is the result of 17 % 5 in C#?', N'3'),
            (N'What is the result of 17 % 5 in C#?', N'2'),
            (N'What is the result of 17 % 5 in C#?', N'4'),
            (N'What is the result of 17 % 5 in C#?', N'12'),

            (N'Which loop is guaranteed to execute its body at least once?', N'foreach'),
            (N'Which loop is guaranteed to execute its body at least once?', N'while'),
            (N'Which loop is guaranteed to execute its body at least once?', N'do-while'),
            (N'Which loop is guaranteed to execute its body at least once?', N'for'),

            (N'Which method is the entry point of a C# console application?', N'Run'),
            (N'Which method is the entry point of a C# console application?', N'Main'),
            (N'Which method is the entry point of a C# console application?', N'Start'),
            (N'Which method is the entry point of a C# console application?', N'Init'),

            (N'Which keyword immediately exits the loop that contains it?', N'skip'),
            (N'Which keyword immediately exits the loop that contains it?', N'exit'),
            (N'Which keyword immediately exits the loop that contains it?', N'break'),
            (N'Which keyword immediately exits the loop that contains it?', N'continue'),

            (N'What does int.Parse("123") do?', N'Converts the integer 123 to a string'),
            (N'What does int.Parse("123") do?', N'Returns true if the string is a number'),
            (N'What does int.Parse("123") do?', N'Returns the length of the string'),
            (N'What does int.Parse("123") do?', N'Converts the string to the integer 123'),

            (N'Which statement correctly declares an array of 5 integers?', N'array int a = 5;'),
            (N'Which statement correctly declares an array of 5 integers?', N'int[] a = new int[5];'),
            (N'Which statement correctly declares an array of 5 integers?', N'int[5] a;'),
            (N'Which statement correctly declares an array of 5 integers?', N'int a[5];'),

            (N'Which data type is used to store a sequence of characters such as a name?', N'char'),
            (N'Which data type is used to store a sequence of characters such as a name?', N'text'),
            (N'Which data type is used to store a sequence of characters such as a name?', N'string'),
            (N'Which data type is used to store a sequence of characters such as a name?', N'str'),

            (N'Which operator checks whether two values are equal in C#?', N'='),
            (N'Which operator checks whether two values are equal in C#?', N':='),
            (N'Which operator checks whether two values are equal in C#?', N'==='),
            (N'Which operator checks whether two values are equal in C#?', N'=='),

            (N'What is the default value of an int field in a class?', N'undefined'),
            (N'What is the default value of an int field in a class?', N'0'),
            (N'What is the default value of an int field in a class?', N'null'),
            (N'What is the default value of an int field in a class?', N'1'),

            (N'Which keyword declares a constant whose value cannot change?', N'immutable'),
            (N'Which keyword declares a constant whose value cannot change?', N'static'),
            (N'Which keyword declares a constant whose value cannot change?', N'final'),
            (N'Which keyword declares a constant whose value cannot change?', N'const'),

            (N'What does Console.WriteLine do?', N'Clears the console screen'),
            (N'What does Console.WriteLine do?', N'Prints text without a new line'),
            (N'What does Console.WriteLine do?', N'Prints text followed by a new line'),
            (N'What does Console.WriteLine do?', N'Reads a line typed by the user'),

            (N'Which block is used to handle an exception thrown inside a try block?', N'finally'),
            (N'Which block is used to handle an exception thrown inside a try block?', N'using'),
            (N'Which block is used to handle an exception thrown inside a try block?', N'catch'),
            (N'Which block is used to handle an exception thrown inside a try block?', N'throw'),

            (N'What is the result of 5 / 2 when both operands are of type int?', N'2.5'),
            (N'What is the result of 5 / 2 when both operands are of type int?', N'2.0'),
            (N'What is the result of 5 / 2 when both operands are of type int?', N'3'),
            (N'What is the result of 5 / 2 when both operands are of type int?', N'2'),

            (N'C# is a case-sensitive language.', N'True'),
            (N'C# is a case-sensitive language.', N'False'),

            (N'A local variable can be read before it is assigned any value.', N'True'),
            (N'A local variable can be read before it is assigned any value.', N'False'),

            (N'Strings in C# are immutable.', N'True'),
            (N'Strings in C# are immutable.', N'False'),

            (N'The foreach loop can be used to iterate over the elements of an array.', N'True'),
            (N'The foreach loop can be used to iterate over the elements of an array.', N'False'),

            (N'In C#, a single = sign is used to compare two values.', N'True'),
            (N'In C#, a single = sign is used to compare two values.', N'False'),

            (N'In C#, the file name must always match the name of the public class inside it.', N'True'),
            (N'In C#, the file name must always match the name of the public class inside it.', N'False'),

            (N'The switch statement can be used with string values.', N'True'),
            (N'The switch statement can be used with string values.', N'False'),

            (N'An int variable can store the value 3.5.', N'True'),
            (N'An int variable can store the value 3.5.', N'False'),

            (N'A finally block runs whether or not an exception was thrown.', N'True'),
            (N'A finally block runs whether or not an exception was thrown.', N'False'),

            (N'Arrays in C# have a fixed size after they are created.', N'True'),
            (N'Arrays in C# have a fixed size after they are created.', N'False'),

            -- C# / OOP in C#
            (N'Which keyword creates an object from a class?', N'new'),
            (N'Which keyword creates an object from a class?', N'create'),
            (N'Which keyword creates an object from a class?', N'make'),
            (N'Which keyword creates an object from a class?', N'object'),

            (N'Which symbol is used to make a class inherit from another class in C#?', N':'),
            (N'Which symbol is used to make a class inherit from another class in C#?', N'::'),
            (N'Which symbol is used to make a class inherit from another class in C#?', N'extends'),
            (N'Which symbol is used to make a class inherit from another class in C#?', N'->'),

            (N'Which access modifier makes a member visible only inside its own class?', N'internal'),
            (N'Which access modifier makes a member visible only inside its own class?', N'private'),
            (N'Which access modifier makes a member visible only inside its own class?', N'public'),
            (N'Which access modifier makes a member visible only inside its own class?', N'protected'),

            (N'Which keyword lets a derived class provide its own version of a base class method that was marked as overridable?', N'redefine'),
            (N'Which keyword lets a derived class provide its own version of a base class method that was marked as overridable?', N'override'),
            (N'Which keyword lets a derived class provide its own version of a base class method that was marked as overridable?', N'replace'),
            (N'Which keyword lets a derived class provide its own version of a base class method that was marked as overridable?', N'overload'),

            (N'Which keyword marks a base class method so that derived classes can override it?', N'readonly'),
            (N'Which keyword marks a base class method so that derived classes can override it?', N'static'),
            (N'Which keyword marks a base class method so that derived classes can override it?', N'sealed'),
            (N'Which keyword marks a base class method so that derived classes can override it?', N'virtual'),

            (N'What is a constructor?', N'A special method that runs when an object is created'),
            (N'What is a constructor?', N'A variable that stores the class name'),
            (N'What is a constructor?', N'A method that destroys the object'),
            (N'What is a constructor?', N'A method that must return a value'),

            (N'Which kind of class cannot be instantiated and is designed to be inherited from?', N'sealed class'),
            (N'Which kind of class cannot be instantiated and is designed to be inherited from?', N'abstract class'),
            (N'Which kind of class cannot be instantiated and is designed to be inherited from?', N'generic class'),
            (N'Which kind of class cannot be instantiated and is designed to be inherited from?', N'partial class'),

            (N'Which keyword prevents a class from being used as a base class?', N'partial'),
            (N'Which keyword prevents a class from being used as a base class?', N'abstract'),
            (N'Which keyword prevents a class from being used as a base class?', N'virtual'),
            (N'Which keyword prevents a class from being used as a base class?', N'sealed'),

            (N'What does encapsulation mean?', N'Inheriting from several classes at once'),
            (N'What does encapsulation mean?', N'Hiding the internal data of a class and exposing it through members such as properties and methods'),
            (N'What does encapsulation mean?', N'Converting one data type to another'),
            (N'What does encapsulation mean?', N'Creating many methods with the same name'),

            (N'Which feature allows several methods with the same name but different parameters in one class?', N'Inheritance'),
            (N'Which feature allows several methods with the same name but different parameters in one class?', N'Method overloading'),
            (N'Which feature allows several methods with the same name but different parameters in one class?', N'Method overriding'),
            (N'Which feature allows several methods with the same name but different parameters in one class?', N'Encapsulation'),

            (N'From how many base classes can a C# class directly inherit?', N'None'),
            (N'From how many base classes can a C# class directly inherit?', N'Two'),
            (N'From how many base classes can a C# class directly inherit?', N'Any number'),
            (N'From how many base classes can a C# class directly inherit?', N'One'),

            (N'Which keyword refers to the base class from inside a derived class?', N'base'),
            (N'Which keyword refers to the base class from inside a derived class?', N'super'),
            (N'Which keyword refers to the base class from inside a derived class?', N'root'),
            (N'Which keyword refers to the base class from inside a derived class?', N'parent'),

            (N'Which construct defines a contract of members that implementing classes must provide?', N'interface'),
            (N'Which construct defines a contract of members that implementing classes must provide?', N'struct'),
            (N'Which construct defines a contract of members that implementing classes must provide?', N'enum'),
            (N'Which construct defines a contract of members that implementing classes must provide?', N'delegate'),

            (N'What is a property in C#?', N'A constructor with parameters'),
            (N'What is a property in C#?', N'A method that always returns void'),
            (N'What is a property in C#?', N'A variable that exists only inside a loop'),
            (N'What is a property in C#?', N'A member with get and set accessors that controls access to a field'),

            (N'Which keyword refers to the current instance of a class?', N'self'),
            (N'Which keyword refers to the current instance of a class?', N'this'),
            (N'Which keyword refers to the current instance of a class?', N'me'),
            (N'Which keyword refers to the current instance of a class?', N'current'),

            (N'A class can implement more than one interface.', N'True'),
            (N'A class can implement more than one interface.', N'False'),

            (N'An abstract class can contain both abstract and non-abstract methods.', N'True'),
            (N'An abstract class can contain both abstract and non-abstract methods.', N'False'),

            (N'A private member of a base class can be accessed directly from a derived class.', N'True'),
            (N'A private member of a base class can be accessed directly from a derived class.', N'False'),

            (N'A constructor has the same name as its class.', N'True'),
            (N'A constructor has the same name as its class.', N'False'),

            (N'A constructor can have a return type such as int.', N'True'),
            (N'A constructor can have a return type such as int.', N'False'),

            (N'An object is an instance of a class.', N'True'),
            (N'An object is an instance of a class.', N'False'),

            (N'Static members belong to the class itself rather than to a specific object.', N'True'),
            (N'Static members belong to the class itself rather than to a specific object.', N'False'),

            (N'A struct in C# is a reference type.', N'True'),
            (N'A struct in C# is a reference type.', N'False'),

            (N'Polymorphism lets a base class variable refer to an object of a derived class.', N'True'),
            (N'Polymorphism lets a base class variable refer to an object of a derived class.', N'False'),

            (N'An interface can be instantiated directly with the new keyword.', N'True'),
            (N'An interface can be instantiated directly with the new keyword.', N'False'),

            -- Web Fundamentals / HTML and CSS
            (N'Which HTML tag creates a hyperlink?', N'<url>'),
            (N'Which HTML tag creates a hyperlink?', N'<link>'),
            (N'Which HTML tag creates a hyperlink?', N'<href>'),
            (N'Which HTML tag creates a hyperlink?', N'<a>'),

            (N'Which HTML tag defines the largest heading?', N'<h1>'),
            (N'Which HTML tag defines the largest heading?', N'<head>'),
            (N'Which HTML tag defines the largest heading?', N'<h6>'),
            (N'Which HTML tag defines the largest heading?', N'<header>'),

            (N'Which HTML tag creates an unordered (bulleted) list?', N'<list>'),
            (N'Which HTML tag creates an unordered (bulleted) list?', N'<ol>'),
            (N'Which HTML tag creates an unordered (bulleted) list?', N'<ul>'),
            (N'Which HTML tag creates an unordered (bulleted) list?', N'<li>'),

            (N'Which attribute provides alternative text for an image?', N'src'),
            (N'Which attribute provides alternative text for an image?', N'name'),
            (N'Which attribute provides alternative text for an image?', N'alt'),
            (N'Which attribute provides alternative text for an image?', N'href'),

            (N'Which CSS property changes the color of text?', N'font-color'),
            (N'Which CSS property changes the color of text?', N'text-color'),
            (N'Which CSS property changes the color of text?', N'color'),
            (N'Which CSS property changes the color of text?', N'fgcolor'),

            (N'Which CSS selector targets the element with id="main"?', N'.main'),
            (N'Which CSS selector targets the element with id="main"?', N'*main'),
            (N'Which CSS selector targets the element with id="main"?', N'#main'),
            (N'Which CSS selector targets the element with id="main"?', N'main'),

            (N'Which CSS selector targets all elements that have class="card"?', N'.card'),
            (N'Which CSS selector targets all elements that have class="card"?', N'card'),
            (N'Which CSS selector targets all elements that have class="card"?', N'#card'),
            (N'Which CSS selector targets all elements that have class="card"?', N'*card'),

            (N'Which CSS property creates space between an element''s content and its border?', N'border-spacing'),
            (N'Which CSS property creates space between an element''s content and its border?', N'margin'),
            (N'Which CSS property creates space between an element''s content and its border?', N'spacing'),
            (N'Which CSS property creates space between an element''s content and its border?', N'padding'),

            (N'Which CSS property creates space outside an element''s border?', N'margin'),
            (N'Which CSS property creates space outside an element''s border?', N'padding'),
            (N'Which CSS property creates space outside an element''s border?', N'indent'),
            (N'Which CSS property creates space outside an element''s border?', N'offset'),

            (N'Which tag is the root element of an HTML page?', N'<html>'),
            (N'Which tag is the root element of an HTML page?', N'<head>'),
            (N'Which tag is the root element of an HTML page?', N'<main>'),
            (N'Which tag is the root element of an HTML page?', N'<body>'),

            (N'Which tag creates a table row?', N'<tr>'),
            (N'Which tag creates a table row?', N'<th>'),
            (N'Which tag creates a table row?', N'<td>'),
            (N'Which tag creates a table row?', N'<row>'),

            (N'Which HTML5 element is intended for a block of main navigation links?', N'<section>'),
            (N'Which HTML5 element is intended for a block of main navigation links?', N'<footer>'),
            (N'Which HTML5 element is intended for a block of main navigation links?', N'<nav>'),
            (N'Which HTML5 element is intended for a block of main navigation links?', N'<aside>'),

            (N'How do you write a comment in CSS?', N'# comment'),
            (N'How do you write a comment in CSS?', N'<!-- comment -->'),
            (N'How do you write a comment in CSS?', N'/* comment */'),
            (N'How do you write a comment in CSS?', N'// comment'),

            (N'Which CSS display value turns an element into a flexible box container for its children?', N'inline'),
            (N'Which CSS display value turns an element into a flexible box container for its children?', N'static'),
            (N'Which CSS display value turns an element into a flexible box container for its children?', N'flex'),
            (N'Which CSS display value turns an element into a flexible box container for its children?', N'block'),

            (N'Which tag is used to insert an image in an HTML page?', N'<img>'),
            (N'Which tag is used to insert an image in an HTML page?', N'<src>'),
            (N'Which tag is used to insert an image in an HTML page?', N'<pic>'),
            (N'Which tag is used to insert an image in an HTML page?', N'<image>'),

            (N'The <br> tag inserts a line break.', N'True'),
            (N'The <br> tag inserts a line break.', N'False'),

            (N'HTML tags only work if they are written in lowercase.', N'True'),
            (N'HTML tags only work if they are written in lowercase.', N'False'),

            (N'The value of an id attribute should be unique within a single HTML page.', N'True'),
            (N'The value of an id attribute should be unique within a single HTML page.', N'False'),

            (N'CSS stands for Cascading Style Sheets.', N'True'),
            (N'CSS stands for Cascading Style Sheets.', N'False'),

            (N'The content of the <head> element is displayed in the main area of the browser window.', N'True'),
            (N'The content of the <head> element is displayed in the main area of the browser window.', N'False'),

            (N'An external CSS file is linked to a page using the <link> tag.', N'True'),
            (N'An external CSS file is linked to a page using the <link> tag.', N'False'),

            (N'In the CSS box model, the total space an element takes can include padding and border in addition to its content.', N'True'),
            (N'In the CSS box model, the total space an element takes can include padding and border in addition to its content.', N'False'),

            (N'The <div> element is an inline element by default.', N'True'),
            (N'The <div> element is an inline element by default.', N'False'),

            (N'HTML attributes are written inside the opening tag.', N'True'),
            (N'HTML attributes are written inside the opening tag.', N'False'),

            (N'Every HTML element requires a closing tag, including <br> and <img>.', N'True'),
            (N'Every HTML element requires a closing tag, including <br> and <img>.', N'False'),

            -- Web Fundamentals / JavaScript and HTTP
            (N'Which keyword declares a block-scoped variable that can be reassigned in JavaScript?', N'var'),
            (N'Which keyword declares a block-scoped variable that can be reassigned in JavaScript?', N'const'),
            (N'Which keyword declares a block-scoped variable that can be reassigned in JavaScript?', N'static'),
            (N'Which keyword declares a block-scoped variable that can be reassigned in JavaScript?', N'let'),

            (N'What does the === operator do in JavaScript?', N'Compares both the value and the type'),
            (N'What does the === operator do in JavaScript?', N'Assigns a value to a variable'),
            (N'What does the === operator do in JavaScript?', N'Compares only the types'),
            (N'What does the === operator do in JavaScript?', N'Compares only the values after type conversion'),

            (N'Which array method adds an element to the end of the array?', N'unshift()'),
            (N'Which array method adds an element to the end of the array?', N'push()'),
            (N'Which array method adds an element to the end of the array?', N'shift()'),
            (N'Which array method adds an element to the end of the array?', N'pop()'),

            (N'Which HTTP method is normally used to retrieve data from a server?', N'GET'),
            (N'Which HTTP method is normally used to retrieve data from a server?', N'POST'),
            (N'Which HTTP method is normally used to retrieve data from a server?', N'PUT'),
            (N'Which HTTP method is normally used to retrieve data from a server?', N'DELETE'),

            (N'What does the HTTP status code 404 mean?', N'The requested resource was not found'),
            (N'What does the HTTP status code 404 mean?', N'The request succeeded'),
            (N'What does the HTTP status code 404 mean?', N'The server had an internal error'),
            (N'What does the HTTP status code 404 mean?', N'The request was redirected'),

            (N'Which family of HTTP status codes indicates a successful request?', N'5xx'),
            (N'Which family of HTTP status codes indicates a successful request?', N'4xx'),
            (N'Which family of HTTP status codes indicates a successful request?', N'3xx'),
            (N'Which family of HTTP status codes indicates a successful request?', N'2xx'),

            (N'Which HTTP method is typically used to create a new resource by sending data in the request body?', N'GET'),
            (N'Which HTTP method is typically used to create a new resource by sending data in the request body?', N'HEAD'),
            (N'Which HTTP method is typically used to create a new resource by sending data in the request body?', N'OPTIONS'),
            (N'Which HTTP method is typically used to create a new resource by sending data in the request body?', N'POST'),

            (N'Which function converts a JSON string into a JavaScript object?', N'JSON.object()'),
            (N'Which function converts a JSON string into a JavaScript object?', N'JSON.parse()'),
            (N'Which function converts a JSON string into a JavaScript object?', N'JSON.decode()'),
            (N'Which function converts a JSON string into a JavaScript object?', N'JSON.stringify()'),

            (N'Which method selects an element from the page by its id?', N'document.queryId()'),
            (N'Which method selects an element from the page by its id?', N'document.findId()'),
            (N'Which method selects an element from the page by its id?', N'document.getElement()'),
            (N'Which method selects an element from the page by its id?', N'document.getElementById()'),

            (N'What does HTTPS add compared with HTTP?', N'Faster page loading'),
            (N'What does HTTPS add compared with HTTP?', N'Automatic caching of pages'),
            (N'What does HTTPS add compared with HTTP?', N'Support for images'),
            (N'What does HTTPS add compared with HTTP?', N'Encryption of the data in transit'),

            (N'What does typeof "hello" return in JavaScript?', N'"char"'),
            (N'What does typeof "hello" return in JavaScript?', N'"object"'),
            (N'What does typeof "hello" return in JavaScript?', N'"text"'),
            (N'What does typeof "hello" return in JavaScript?', N'"string"'),

            (N'Which event fires when the user clicks an element?', N'press'),
            (N'Which event fires when the user clicks an element?', N'hover'),
            (N'Which event fires when the user clicks an element?', N'tap'),
            (N'Which event fires when the user clicks an element?', N'click'),

            (N'Which keyword defines a function in classic JavaScript syntax?', N'function'),
            (N'Which keyword defines a function in classic JavaScript syntax?', N'method'),
            (N'Which keyword defines a function in classic JavaScript syntax?', N'func'),
            (N'Which keyword defines a function in classic JavaScript syntax?', N'def'),

            (N'Which status code is the standard "OK" response of an HTTP server?', N'200'),
            (N'Which status code is the standard "OK" response of an HTTP server?', N'301'),
            (N'Which status code is the standard "OK" response of an HTTP server?', N'500'),
            (N'Which status code is the standard "OK" response of an HTTP server?', N'404'),

            (N'What do the headers of an HTTP request contain?', N'Only the HTML of the page'),
            (N'What do the headers of an HTTP request contain?', N'The database query'),
            (N'What do the headers of an HTTP request contain?', N'Metadata such as the content type and cookies'),
            (N'What do the headers of an HTTP request contain?', N'The source code of the server'),

            (N'JavaScript and Java are the same language.', N'True'),
            (N'JavaScript and Java are the same language.', N'False'),

            (N'JSON is a text-based format for exchanging data.', N'True'),
            (N'JSON is a text-based format for exchanging data.', N'False'),

            (N'An HTTP GET request normally sends its data in the request body.', N'True'),
            (N'An HTTP GET request normally sends its data in the request body.', N'False'),

            (N'A variable declared with const cannot be reassigned.', N'True'),
            (N'A variable declared with const cannot be reassigned.', N'False'),

            (N'JavaScript can change the content of an HTML page after it has loaded.', N'True'),
            (N'JavaScript can change the content of an HTML page after it has loaded.', N'False'),

            (N'HTTP is a stateless protocol.', N'True'),
            (N'HTTP is a stateless protocol.', N'False'),

            (N'Array indexes in JavaScript start from 1.', N'True'),
            (N'Array indexes in JavaScript start from 1.', N'False'),

            (N'The status code 500 indicates an error on the server side.', N'True'),
            (N'The status code 500 indicates an error on the server side.', N'False'),

            (N'The DOM represents an HTML page as a tree of objects that JavaScript can access.', N'True'),
            (N'The DOM represents an HTML page as a tree of objects that JavaScript can access.', N'False'),

            (N'In JavaScript, NaN === NaN evaluates to true.', N'True'),
            (N'In JavaScript, NaN === NaN evaluates to true.', N'False'),

            -- Data Structures / Linear Data Structures
            (N'Which principle does a stack follow?', N'Last in, first out'),
            (N'Which principle does a stack follow?', N'Random access'),
            (N'Which principle does a stack follow?', N'First in, first out'),
            (N'Which principle does a stack follow?', N'Priority order'),

            (N'Which principle does a queue follow?', N'Sorted order'),
            (N'Which principle does a queue follow?', N'First in, first out'),
            (N'Which principle does a queue follow?', N'Last in, first out'),
            (N'Which principle does a queue follow?', N'Random order'),

            (N'Which stack operation adds an element to the top?', N'peek'),
            (N'Which stack operation adds an element to the top?', N'dequeue'),
            (N'Which stack operation adds an element to the top?', N'push'),
            (N'Which stack operation adds an element to the top?', N'pop'),

            (N'Which operation removes the front element of a queue?', N'insert'),
            (N'Which operation removes the front element of a queue?', N'dequeue'),
            (N'Which operation removes the front element of a queue?', N'enqueue'),
            (N'Which operation removes the front element of a queue?', N'push'),

            (N'What is the time complexity of reading an array element by its index?', N'O(log n)'),
            (N'What is the time complexity of reading an array element by its index?', N'O(n)'),
            (N'What is the time complexity of reading an array element by its index?', N'O(n^2)'),
            (N'What is the time complexity of reading an array element by its index?', N'O(1)'),

            (N'What is the time complexity of searching for a value in an unsorted array?', N'O(n log n)'),
            (N'What is the time complexity of searching for a value in an unsorted array?', N'O(n)'),
            (N'What is the time complexity of searching for a value in an unsorted array?', N'O(log n)'),
            (N'What is the time complexity of searching for a value in an unsorted array?', N'O(1)'),

            (N'What does each node of a singly linked list contain?', N'Data and a reference to the previous node only'),
            (N'What does each node of a singly linked list contain?', N'Data and a reference to the next node'),
            (N'What does each node of a singly linked list contain?', N'Data and the index of the node'),
            (N'What does each node of a singly linked list contain?', N'Only the data value'),

            (N'Which structure allows inserting at the beginning in O(1) time without shifting other elements?', N'Linked list'),
            (N'Which structure allows inserting at the beginning in O(1) time without shifting other elements?', N'Array'),
            (N'Which structure allows inserting at the beginning in O(1) time without shifting other elements?', N'String'),
            (N'Which structure allows inserting at the beginning in O(1) time without shifting other elements?', N'Sorted array'),

            (N'Which data structure is typically used to implement the undo feature of an editor?', N'Binary tree'),
            (N'Which data structure is typically used to implement the undo feature of an editor?', N'Stack'),
            (N'Which data structure is typically used to implement the undo feature of an editor?', N'Hash table'),
            (N'Which data structure is typically used to implement the undo feature of an editor?', N'Queue'),

            (N'Which data structure is the best fit for a list of print jobs waiting in order of arrival?', N'Stack'),
            (N'Which data structure is the best fit for a list of print jobs waiting in order of arrival?', N'Queue'),
            (N'Which data structure is the best fit for a list of print jobs waiting in order of arrival?', N'Hash table'),
            (N'Which data structure is the best fit for a list of print jobs waiting in order of arrival?', N'Binary tree'),

            (N'What does the peek operation do on a stack?', N'Adds a new element'),
            (N'What does the peek operation do on a stack?', N'Empties the stack'),
            (N'What does the peek operation do on a stack?', N'Returns the top element without removing it'),
            (N'What does the peek operation do on a stack?', N'Removes the top element'),

            (N'What happens when you push an element onto a full fixed-size stack?', N'Memory leak'),
            (N'What happens when you push an element onto a full fixed-size stack?', N'Deadlock'),
            (N'What happens when you push an element onto a full fixed-size stack?', N'Stack overflow'),
            (N'What happens when you push an element onto a full fixed-size stack?', N'Stack underflow'),

            (N'What happens when you pop from an empty stack?', N'Stack overflow'),
            (N'What happens when you pop from an empty stack?', N'Stack underflow'),
            (N'What happens when you pop from an empty stack?', N'Queue overflow'),
            (N'What happens when you pop from an empty stack?', N'Heap overflow'),

            (N'Which kind of linked list has its last node pointing back to the first node?', N'Sorted array list'),
            (N'Which kind of linked list has its last node pointing back to the first node?', N'Singly linked list'),
            (N'Which kind of linked list has its last node pointing back to the first node?', N'Doubly linked list'),
            (N'Which kind of linked list has its last node pointing back to the first node?', N'Circular linked list'),

            (N'Which is an advantage of arrays over linked lists?', N'Each element needs no memory at all'),
            (N'Which is an advantage of arrays over linked lists?', N'Constant-time insertion at the beginning'),
            (N'Which is an advantage of arrays over linked lists?', N'Direct access to any element by its index'),
            (N'Which is an advantage of arrays over linked lists?', N'The size can grow with no cost'),

            (N'An array stores its elements in contiguous memory locations.', N'True'),
            (N'An array stores its elements in contiguous memory locations.', N'False'),

            (N'In a stack, elements can be removed directly from the middle.', N'True'),
            (N'In a stack, elements can be removed directly from the middle.', N'False'),

            (N'A queue adds new elements at the rear and removes elements from the front.', N'True'),
            (N'A queue adds new elements at the rear and removes elements from the front.', N'False'),

            (N'Inserting an element in the middle of an array may require shifting other elements.', N'True'),
            (N'Inserting an element in the middle of an array may require shifting other elements.', N'False'),

            (N'A node of a doubly linked list stores references to both its previous and next nodes.', N'True'),
            (N'A node of a doubly linked list stores references to both its previous and next nodes.', N'False'),

            (N'The elements of a linked list can be accessed directly by index in O(1) time.', N'True'),
            (N'The elements of a linked list can be accessed directly by index in O(1) time.', N'False'),

            (N'The size of a static array can change after it is created.', N'True'),
            (N'The size of a static array can change after it is created.', N'False'),

            (N'Recursive function calls use the call stack.', N'True'),
            (N'Recursive function calls use the call stack.', N'False'),

            (N'The peek operation removes the top element of a stack.', N'True'),
            (N'The peek operation removes the top element of a stack.', N'False'),

            (N'A stack can be implemented using either an array or a linked list.', N'True'),
            (N'A stack can be implemented using either an array or a linked list.', N'False'),

            -- Data Structures / Trees and Hashing
            (N'How many children can a node of a binary tree have at most?', N'2'),
            (N'How many children can a node of a binary tree have at most?', N'1'),
            (N'How many children can a node of a binary tree have at most?', N'3'),
            (N'How many children can a node of a binary tree have at most?', N'Unlimited'),

            (N'What is the top node of a tree called?', N'Leaf'),
            (N'What is the top node of a tree called?', N'Key'),
            (N'What is the top node of a tree called?', N'Root'),
            (N'What is the top node of a tree called?', N'Branch'),

            (N'What is a node with no children called?', N'Edge'),
            (N'What is a node with no children called?', N'Root'),
            (N'What is a node with no children called?', N'Subtree'),
            (N'What is a node with no children called?', N'Leaf'),

            (N'In a binary search tree, where are the values smaller than a node stored?', N'In its parent node'),
            (N'In a binary search tree, where are the values smaller than a node stored?', N'In its left subtree'),
            (N'In a binary search tree, where are the values smaller than a node stored?', N'Only in the root'),
            (N'In a binary search tree, where are the values smaller than a node stored?', N'In its right subtree'),

            (N'Which traversal of a binary search tree visits the values in ascending order?', N'Pre-order'),
            (N'Which traversal of a binary search tree visits the values in ascending order?', N'In-order'),
            (N'Which traversal of a binary search tree visits the values in ascending order?', N'Post-order'),
            (N'Which traversal of a binary search tree visits the values in ascending order?', N'Level-order'),

            (N'In which order does a pre-order traversal visit the nodes?', N'Root, left, right'),
            (N'In which order does a pre-order traversal visit the nodes?', N'Left, root, right'),
            (N'In which order does a pre-order traversal visit the nodes?', N'Left, right, root'),
            (N'In which order does a pre-order traversal visit the nodes?', N'Right, root, left'),

            (N'What is the average search time in a balanced binary search tree?', N'O(1)'),
            (N'What is the average search time in a balanced binary search tree?', N'O(n^2)'),
            (N'What is the average search time in a balanced binary search tree?', N'O(n)'),
            (N'What is the average search time in a balanced binary search tree?', N'O(log n)'),

            (N'Which data structure uses a hash function to map keys to positions?', N'Stack'),
            (N'Which data structure uses a hash function to map keys to positions?', N'Hash table'),
            (N'Which data structure uses a hash function to map keys to positions?', N'Queue'),
            (N'Which data structure uses a hash function to map keys to positions?', N'Linked list'),

            (N'What is it called when two different keys map to the same position in a hash table?', N'Rotation'),
            (N'What is it called when two different keys map to the same position in a hash table?', N'Underflow'),
            (N'What is it called when two different keys map to the same position in a hash table?', N'Collision'),
            (N'What is it called when two different keys map to the same position in a hash table?', N'Traversal'),

            (N'What is the average lookup time in a hash table with a good hash function?', N'O(n log n)'),
            (N'What is the average lookup time in a hash table with a good hash function?', N'O(n)'),
            (N'What is the average lookup time in a hash table with a good hash function?', N'O(1)'),
            (N'What is the average lookup time in a hash table with a good hash function?', N'O(log n)'),

            (N'Which traversal visits the nodes of a tree level by level using a queue?', N'Pre-order'),
            (N'Which traversal visits the nodes of a tree level by level using a queue?', N'Level-order (breadth-first)'),
            (N'Which traversal visits the nodes of a tree level by level using a queue?', N'In-order'),
            (N'Which traversal visits the nodes of a tree level by level using a queue?', N'Post-order'),

            (N'How many edges does a tree with n nodes have?', N'2n'),
            (N'How many edges does a tree with n nodes have?', N'n + 1'),
            (N'How many edges does a tree with n nodes have?', N'n - 1'),
            (N'How many edges does a tree with n nodes have?', N'n'),

            (N'Which sorting algorithm repeatedly swaps adjacent elements that are in the wrong order?', N'Quick sort'),
            (N'Which sorting algorithm repeatedly swaps adjacent elements that are in the wrong order?', N'Merge sort'),
            (N'Which sorting algorithm repeatedly swaps adjacent elements that are in the wrong order?', N'Heap sort'),
            (N'Which sorting algorithm repeatedly swaps adjacent elements that are in the wrong order?', N'Bubble sort'),

            (N'Which search algorithm requires the data to be sorted?', N'Binary search'),
            (N'Which search algorithm requires the data to be sorted?', N'Depth-first search'),
            (N'Which search algorithm requires the data to be sorted?', N'Breadth-first search'),
            (N'Which search algorithm requires the data to be sorted?', N'Linear search'),

            (N'What is the time complexity of binary search?', N'O(n)'),
            (N'What is the time complexity of binary search?', N'O(n^2)'),
            (N'What is the time complexity of binary search?', N'O(log n)'),
            (N'What is the time complexity of binary search?', N'O(1)'),

            (N'In a binary search tree, the value of the left child is smaller than the value of its parent.', N'True'),
            (N'In a binary search tree, the value of the left child is smaller than the value of its parent.', N'False'),

            (N'A tree can contain cycles.', N'True'),
            (N'A tree can contain cycles.', N'False'),

            (N'Binary search can be applied to an unsorted array.', N'True'),
            (N'Binary search can be applied to an unsorted array.', N'False'),

            (N'Merge sort uses the divide and conquer approach.', N'True'),
            (N'Merge sort uses the divide and conquer approach.', N'False'),

            (N'An in-order traversal of a binary search tree returns the values in descending order.', N'True'),
            (N'An in-order traversal of a binary search tree returns the values in descending order.', N'False'),

            (N'A hash table can store key-value pairs.', N'True'),
            (N'A hash table can store key-value pairs.', N'False'),

            (N'A tree with n nodes has exactly n edges.', N'True'),
            (N'A tree with n nodes has exactly n edges.', N'False'),

            (N'Every leaf node of a tree has no children.', N'True'),
            (N'Every leaf node of a tree has no children.', N'False'),

            (N'Bubble sort is generally faster than merge sort on large lists.', N'True'),
            (N'Bubble sort is generally faster than merge sort on large lists.', N'False'),

            (N'Keeping a binary search tree balanced keeps its height small.', N'True'),
            (N'Keeping a binary search tree balanced keeps its height small.', N'False'),

            -- Networking Basics / Network Models and Protocols
            (N'How many layers does the OSI model have?', N'4'),
            (N'How many layers does the OSI model have?', N'5'),
            (N'How many layers does the OSI model have?', N'8'),
            (N'How many layers does the OSI model have?', N'7'),

            (N'Which OSI layer is responsible for routing packets between networks?', N'Data link layer'),
            (N'Which OSI layer is responsible for routing packets between networks?', N'Network layer'),
            (N'Which OSI layer is responsible for routing packets between networks?', N'Session layer'),
            (N'Which OSI layer is responsible for routing packets between networks?', N'Transport layer'),

            (N'Which protocol is used to load web pages in a browser?', N'SMTP'),
            (N'Which protocol is used to load web pages in a browser?', N'DNS'),
            (N'Which protocol is used to load web pages in a browser?', N'HTTP'),
            (N'Which protocol is used to load web pages in a browser?', N'FTP'),

            (N'Which protocol translates domain names into IP addresses?', N'ARP'),
            (N'Which protocol translates domain names into IP addresses?', N'DNS'),
            (N'Which protocol translates domain names into IP addresses?', N'ICMP'),
            (N'Which protocol translates domain names into IP addresses?', N'DHCP'),

            (N'Which protocol assigns IP addresses to devices automatically?', N'DHCP'),
            (N'Which protocol assigns IP addresses to devices automatically?', N'NTP'),
            (N'Which protocol assigns IP addresses to devices automatically?', N'DNS'),
            (N'Which protocol assigns IP addresses to devices automatically?', N'ARP'),

            (N'Which transport protocol is connection-oriented and reliable?', N'IP'),
            (N'Which transport protocol is connection-oriented and reliable?', N'ICMP'),
            (N'Which transport protocol is connection-oriented and reliable?', N'TCP'),
            (N'Which transport protocol is connection-oriented and reliable?', N'UDP'),

            (N'Which transport protocol is connectionless and does not guarantee delivery?', N'UDP'),
            (N'Which transport protocol is connectionless and does not guarantee delivery?', N'TCP'),
            (N'Which transport protocol is connectionless and does not guarantee delivery?', N'HTTP'),
            (N'Which transport protocol is connectionless and does not guarantee delivery?', N'SMTP'),

            (N'Which protocol is used to send email from a client to a mail server?', N'FTP'),
            (N'Which protocol is used to send email from a client to a mail server?', N'SMTP'),
            (N'Which protocol is used to send email from a client to a mail server?', N'IMAP'),
            (N'Which protocol is used to send email from a client to a mail server?', N'POP3'),

            (N'What is the default port number of HTTP?', N'25'),
            (N'What is the default port number of HTTP?', N'443'),
            (N'What is the default port number of HTTP?', N'21'),
            (N'What is the default port number of HTTP?', N'80'),

            (N'What is the default port number of HTTPS?', N'80'),
            (N'What is the default port number of HTTPS?', N'22'),
            (N'What is the default port number of HTTPS?', N'53'),
            (N'What is the default port number of HTTPS?', N'443'),

            (N'Which OSI layer deals with MAC addresses?', N'Network layer'),
            (N'Which OSI layer deals with MAC addresses?', N'Data link layer'),
            (N'Which OSI layer deals with MAC addresses?', N'Transport layer'),
            (N'Which OSI layer deals with MAC addresses?', N'Physical layer'),

            (N'Which protocol is used for secure remote login to another computer?', N'HTTP'),
            (N'Which protocol is used for secure remote login to another computer?', N'FTP'),
            (N'Which protocol is used for secure remote login to another computer?', N'Telnet'),
            (N'Which protocol is used for secure remote login to another computer?', N'SSH'),

            (N'Which TCP/IP layer contains protocols such as HTTP, FTP and SMTP?', N'Transport layer'),
            (N'Which TCP/IP layer contains protocols such as HTTP, FTP and SMTP?', N'Network access layer'),
            (N'Which TCP/IP layer contains protocols such as HTTP, FTP and SMTP?', N'Internet layer'),
            (N'Which TCP/IP layer contains protocols such as HTTP, FTP and SMTP?', N'Application layer'),

            (N'Which protocol does the ping command use to test connectivity?', N'FTP'),
            (N'Which protocol does the ping command use to test connectivity?', N'DNS'),
            (N'Which protocol does the ping command use to test connectivity?', N'ICMP'),
            (N'Which protocol does the ping command use to test connectivity?', N'SMTP'),

            (N'What is the three-way handshake used for?', N'Assigning IP addresses'),
            (N'What is the three-way handshake used for?', N'Encrypting the data'),
            (N'What is the three-way handshake used for?', N'Resolving domain names'),
            (N'What is the three-way handshake used for?', N'Establishing a TCP connection'),

            (N'TCP guarantees that data arrives in order.', N'True'),
            (N'TCP guarantees that data arrives in order.', N'False'),

            (N'UDP establishes a connection with a handshake before it sends data.', N'True'),
            (N'UDP establishes a connection with a handshake before it sends data.', N'False'),

            (N'DNS translates domain names into IP addresses.', N'True'),
            (N'DNS translates domain names into IP addresses.', N'False'),

            (N'HTTP sends the data in encrypted form by default.', N'True'),
            (N'HTTP sends the data in encrypted form by default.', N'False'),

            (N'The OSI model has seven layers.', N'True'),
            (N'The OSI model has seven layers.', N'False'),

            (N'FTP is used to transfer files between computers.', N'True'),
            (N'FTP is used to transfer files between computers.', N'False'),

            (N'The transport layer is responsible for the physical cabling of the network.', N'True'),
            (N'The transport layer is responsible for the physical cabling of the network.', N'False'),

            (N'SMTP is used for sending email.', N'True'),
            (N'SMTP is used for sending email.', N'False'),

            (N'A port number identifies a specific application or service on a host.', N'True'),
            (N'A port number identifies a specific application or service on a host.', N'False'),

            (N'ICMP is mainly used to carry the content of web pages.', N'True'),
            (N'ICMP is mainly used to carry the content of web pages.', N'False'),

            -- Networking Basics / IP Addressing and Devices
            (N'How many bits long is an IPv4 address?', N'64'),
            (N'How many bits long is an IPv4 address?', N'16'),
            (N'How many bits long is an IPv4 address?', N'128'),
            (N'How many bits long is an IPv4 address?', N'32'),

            (N'How many bits long is an IPv6 address?', N'32'),
            (N'How many bits long is an IPv6 address?', N'128'),
            (N'How many bits long is an IPv6 address?', N'256'),
            (N'How many bits long is an IPv6 address?', N'64'),

            (N'Which device connects different networks and forwards packets between them?', N'Router'),
            (N'Which device connects different networks and forwards packets between them?', N'Repeater'),
            (N'Which device connects different networks and forwards packets between them?', N'Hub'),
            (N'Which device connects different networks and forwards packets between them?', N'Switch'),

            (N'Which device forwards frames inside a LAN using MAC addresses?', N'Switch'),
            (N'Which device forwards frames inside a LAN using MAC addresses?', N'Repeater'),
            (N'Which device forwards frames inside a LAN using MAC addresses?', N'Modem'),
            (N'Which device forwards frames inside a LAN using MAC addresses?', N'Router'),

            (N'What is the purpose of a subnet mask?', N'To assign MAC addresses'),
            (N'What is the purpose of a subnet mask?', N'To separate the network part from the host part of an IP address'),
            (N'What is the purpose of a subnet mask?', N'To speed up the connection'),
            (N'What is the purpose of a subnet mask?', N'To encrypt IP packets'),

            (N'How many usable host addresses does an IPv4 /24 network provide?', N'255'),
            (N'How many usable host addresses does an IPv4 /24 network provide?', N'256'),
            (N'How many usable host addresses does an IPv4 /24 network provide?', N'254'),
            (N'How many usable host addresses does an IPv4 /24 network provide?', N'252'),

            (N'Which of the following is a private IPv4 address?', N'142.250.1.1'),
            (N'Which of the following is a private IPv4 address?', N'192.168.1.10'),
            (N'Which of the following is a private IPv4 address?', N'8.8.8.8'),
            (N'Which of the following is a private IPv4 address?', N'93.184.216.34'),

            (N'Which is the IPv4 loopback address?', N'192.168.0.1'),
            (N'Which is the IPv4 loopback address?', N'127.0.0.1'),
            (N'Which is the IPv4 loopback address?', N'255.255.255.255'),
            (N'Which is the IPv4 loopback address?', N'0.0.0.0'),

            (N'How many bits long is a MAC address?', N'48'),
            (N'How many bits long is a MAC address?', N'128'),
            (N'How many bits long is a MAC address?', N'64'),
            (N'How many bits long is a MAC address?', N'32'),

            (N'Which device sends the data it receives out of all its ports without filtering?', N'Router'),
            (N'Which device sends the data it receives out of all its ports without filtering?', N'Switch'),
            (N'Which device sends the data it receives out of all its ports without filtering?', N'Bridge'),
            (N'Which device sends the data it receives out of all its ports without filtering?', N'Hub'),

            (N'What does a firewall do?', N'Translates domain names'),
            (N'What does a firewall do?', N'Filters network traffic according to rules'),
            (N'What does a firewall do?', N'Amplifies the signal'),
            (N'What does a firewall do?', N'Assigns IP addresses'),

            (N'What does NAT do?', N'Encrypts packets'),
            (N'What does NAT do?', N'Assigns MAC addresses'),
            (N'What does NAT do?', N'Translates private IP addresses to a public address'),
            (N'What does NAT do?', N'Compresses data'),

            (N'Which type of network covers a single building or campus?', N'MAN'),
            (N'Which type of network covers a single building or campus?', N'LAN'),
            (N'Which type of network covers a single building or campus?', N'WAN'),
            (N'Which type of network covers a single building or campus?', N'PAN'),

            (N'What is the default gateway?', N'The IP address of the device itself'),
            (N'What is the default gateway?', N'The broadcast address'),
            (N'What is the default gateway?', N'The router that devices use to reach other networks'),
            (N'What is the default gateway?', N'The server that translates names'),

            (N'In which topology are all devices connected to one central device?', N'Star'),
            (N'In which topology are all devices connected to one central device?', N'Ring'),
            (N'In which topology are all devices connected to one central device?', N'Bus'),
            (N'In which topology are all devices connected to one central device?', N'Mesh'),

            (N'A MAC address identifies a network interface card.', N'True'),
            (N'A MAC address identifies a network interface card.', N'False'),

            (N'IPv6 addresses are 32 bits long.', N'True'),
            (N'IPv6 addresses are 32 bits long.', N'False'),

            (N'A switch learns MAC addresses so it can forward frames only to the correct port.', N'True'),
            (N'A switch learns MAC addresses so it can forward frames only to the correct port.', N'False'),

            (N'The address 127.0.0.1 refers to the local computer.', N'True'),
            (N'The address 127.0.0.1 refers to the local computer.', N'False'),

            (N'Two devices on the same network can use the same IP address at the same time without problems.', N'True'),
            (N'Two devices on the same network can use the same IP address at the same time without problems.', N'False'),

            (N'A router connects different networks.', N'True'),
            (N'A router connects different networks.', N'False'),

            (N'A hub is smarter than a switch because it filters the traffic.', N'True'),
            (N'A hub is smarter than a switch because it filters the traffic.', N'False'),

            (N'A subnet mask of 255.255.255.0 is the same as /24.', N'True'),
            (N'A subnet mask of 255.255.255.0 is the same as /24.', N'False'),

            (N'The default gateway is used to reach devices outside the local network.', N'True'),
            (N'The default gateway is used to reach devices outside the local network.', N'False'),

            (N'A WAN usually covers a smaller area than a LAN.', N'True'),
            (N'A WAN usually covers a smaller area than a LAN.', N'False')

    ;

    INSERT INTO Choice (Choice_Text, Question_ID)
    SELECT v.Choice_Text, q.Question_ID
    FROM @Ch v
    JOIN Question q ON q.Question_Text = v.Question_Text AND q.Question_ID > @FirstNewQ;

    /* ============================================================
       3. Model_Answer
       ============================================================ */
    INSERT INTO @MA (Question_Text, Correct_Choice)
    VALUES
            -- C# / C# Basics
            (N'Which keyword declares a local variable whose type is inferred by the compiler?', N'var'),
            (N'Which data type stores true or false values in C#?', N'bool'),
            (N'What is the result of 17 % 5 in C#?', N'2'),
            (N'Which loop is guaranteed to execute its body at least once?', N'do-while'),
            (N'Which method is the entry point of a C# console application?', N'Main'),
            (N'Which keyword immediately exits the loop that contains it?', N'break'),
            (N'What does int.Parse("123") do?', N'Converts the string to the integer 123'),
            (N'Which statement correctly declares an array of 5 integers?', N'int[] a = new int[5];'),
            (N'Which data type is used to store a sequence of characters such as a name?', N'string'),
            (N'Which operator checks whether two values are equal in C#?', N'=='),
            (N'What is the default value of an int field in a class?', N'0'),
            (N'Which keyword declares a constant whose value cannot change?', N'const'),
            (N'What does Console.WriteLine do?', N'Prints text followed by a new line'),
            (N'Which block is used to handle an exception thrown inside a try block?', N'catch'),
            (N'What is the result of 5 / 2 when both operands are of type int?', N'2'),
            (N'C# is a case-sensitive language.', N'True'),
            (N'A local variable can be read before it is assigned any value.', N'False'),
            (N'Strings in C# are immutable.', N'True'),
            (N'The foreach loop can be used to iterate over the elements of an array.', N'True'),
            (N'In C#, a single = sign is used to compare two values.', N'False'),
            (N'In C#, the file name must always match the name of the public class inside it.', N'False'),
            (N'The switch statement can be used with string values.', N'True'),
            (N'An int variable can store the value 3.5.', N'False'),
            (N'A finally block runs whether or not an exception was thrown.', N'True'),
            (N'Arrays in C# have a fixed size after they are created.', N'True'),
            -- C# / OOP in C#
            (N'Which keyword creates an object from a class?', N'new'),
            (N'Which symbol is used to make a class inherit from another class in C#?', N':'),
            (N'Which access modifier makes a member visible only inside its own class?', N'private'),
            (N'Which keyword lets a derived class provide its own version of a base class method that was marked as overridable?', N'override'),
            (N'Which keyword marks a base class method so that derived classes can override it?', N'virtual'),
            (N'What is a constructor?', N'A special method that runs when an object is created'),
            (N'Which kind of class cannot be instantiated and is designed to be inherited from?', N'abstract class'),
            (N'Which keyword prevents a class from being used as a base class?', N'sealed'),
            (N'What does encapsulation mean?', N'Hiding the internal data of a class and exposing it through members such as properties and methods'),
            (N'Which feature allows several methods with the same name but different parameters in one class?', N'Method overloading'),
            (N'From how many base classes can a C# class directly inherit?', N'One'),
            (N'Which keyword refers to the base class from inside a derived class?', N'base'),
            (N'Which construct defines a contract of members that implementing classes must provide?', N'interface'),
            (N'What is a property in C#?', N'A member with get and set accessors that controls access to a field'),
            (N'Which keyword refers to the current instance of a class?', N'this'),
            (N'A class can implement more than one interface.', N'True'),
            (N'An abstract class can contain both abstract and non-abstract methods.', N'True'),
            (N'A private member of a base class can be accessed directly from a derived class.', N'False'),
            (N'A constructor has the same name as its class.', N'True'),
            (N'A constructor can have a return type such as int.', N'False'),
            (N'An object is an instance of a class.', N'True'),
            (N'Static members belong to the class itself rather than to a specific object.', N'True'),
            (N'A struct in C# is a reference type.', N'False'),
            (N'Polymorphism lets a base class variable refer to an object of a derived class.', N'True'),
            (N'An interface can be instantiated directly with the new keyword.', N'False'),
            -- Web Fundamentals / HTML and CSS
            (N'Which HTML tag creates a hyperlink?', N'<a>'),
            (N'Which HTML tag defines the largest heading?', N'<h1>'),
            (N'Which HTML tag creates an unordered (bulleted) list?', N'<ul>'),
            (N'Which attribute provides alternative text for an image?', N'alt'),
            (N'Which CSS property changes the color of text?', N'color'),
            (N'Which CSS selector targets the element with id="main"?', N'#main'),
            (N'Which CSS selector targets all elements that have class="card"?', N'.card'),
            (N'Which CSS property creates space between an element''s content and its border?', N'padding'),
            (N'Which CSS property creates space outside an element''s border?', N'margin'),
            (N'Which tag is the root element of an HTML page?', N'<html>'),
            (N'Which tag creates a table row?', N'<tr>'),
            (N'Which HTML5 element is intended for a block of main navigation links?', N'<nav>'),
            (N'How do you write a comment in CSS?', N'/* comment */'),
            (N'Which CSS display value turns an element into a flexible box container for its children?', N'flex'),
            (N'Which tag is used to insert an image in an HTML page?', N'<img>'),
            (N'The <br> tag inserts a line break.', N'True'),
            (N'HTML tags only work if they are written in lowercase.', N'False'),
            (N'The value of an id attribute should be unique within a single HTML page.', N'True'),
            (N'CSS stands for Cascading Style Sheets.', N'True'),
            (N'The content of the <head> element is displayed in the main area of the browser window.', N'False'),
            (N'An external CSS file is linked to a page using the <link> tag.', N'True'),
            (N'In the CSS box model, the total space an element takes can include padding and border in addition to its content.', N'True'),
            (N'The <div> element is an inline element by default.', N'False'),
            (N'HTML attributes are written inside the opening tag.', N'True'),
            (N'Every HTML element requires a closing tag, including <br> and <img>.', N'False'),
            -- Web Fundamentals / JavaScript and HTTP
            (N'Which keyword declares a block-scoped variable that can be reassigned in JavaScript?', N'let'),
            (N'What does the === operator do in JavaScript?', N'Compares both the value and the type'),
            (N'Which array method adds an element to the end of the array?', N'push()'),
            (N'Which HTTP method is normally used to retrieve data from a server?', N'GET'),
            (N'What does the HTTP status code 404 mean?', N'The requested resource was not found'),
            (N'Which family of HTTP status codes indicates a successful request?', N'2xx'),
            (N'Which HTTP method is typically used to create a new resource by sending data in the request body?', N'POST'),
            (N'Which function converts a JSON string into a JavaScript object?', N'JSON.parse()'),
            (N'Which method selects an element from the page by its id?', N'document.getElementById()'),
            (N'What does HTTPS add compared with HTTP?', N'Encryption of the data in transit'),
            (N'What does typeof "hello" return in JavaScript?', N'"string"'),
            (N'Which event fires when the user clicks an element?', N'click'),
            (N'Which keyword defines a function in classic JavaScript syntax?', N'function'),
            (N'Which status code is the standard "OK" response of an HTTP server?', N'200'),
            (N'What do the headers of an HTTP request contain?', N'Metadata such as the content type and cookies'),
            (N'JavaScript and Java are the same language.', N'False'),
            (N'JSON is a text-based format for exchanging data.', N'True'),
            (N'An HTTP GET request normally sends its data in the request body.', N'False'),
            (N'A variable declared with const cannot be reassigned.', N'True'),
            (N'JavaScript can change the content of an HTML page after it has loaded.', N'True'),
            (N'HTTP is a stateless protocol.', N'True'),
            (N'Array indexes in JavaScript start from 1.', N'False'),
            (N'The status code 500 indicates an error on the server side.', N'True'),
            (N'The DOM represents an HTML page as a tree of objects that JavaScript can access.', N'True'),
            (N'In JavaScript, NaN === NaN evaluates to true.', N'False'),
            -- Data Structures / Linear Data Structures
            (N'Which principle does a stack follow?', N'Last in, first out'),
            (N'Which principle does a queue follow?', N'First in, first out'),
            (N'Which stack operation adds an element to the top?', N'push'),
            (N'Which operation removes the front element of a queue?', N'dequeue'),
            (N'What is the time complexity of reading an array element by its index?', N'O(1)'),
            (N'What is the time complexity of searching for a value in an unsorted array?', N'O(n)'),
            (N'What does each node of a singly linked list contain?', N'Data and a reference to the next node'),
            (N'Which structure allows inserting at the beginning in O(1) time without shifting other elements?', N'Linked list'),
            (N'Which data structure is typically used to implement the undo feature of an editor?', N'Stack'),
            (N'Which data structure is the best fit for a list of print jobs waiting in order of arrival?', N'Queue'),
            (N'What does the peek operation do on a stack?', N'Returns the top element without removing it'),
            (N'What happens when you push an element onto a full fixed-size stack?', N'Stack overflow'),
            (N'What happens when you pop from an empty stack?', N'Stack underflow'),
            (N'Which kind of linked list has its last node pointing back to the first node?', N'Circular linked list'),
            (N'Which is an advantage of arrays over linked lists?', N'Direct access to any element by its index'),
            (N'An array stores its elements in contiguous memory locations.', N'True'),
            (N'In a stack, elements can be removed directly from the middle.', N'False'),
            (N'A queue adds new elements at the rear and removes elements from the front.', N'True'),
            (N'Inserting an element in the middle of an array may require shifting other elements.', N'True'),
            (N'A node of a doubly linked list stores references to both its previous and next nodes.', N'True'),
            (N'The elements of a linked list can be accessed directly by index in O(1) time.', N'False'),
            (N'The size of a static array can change after it is created.', N'False'),
            (N'Recursive function calls use the call stack.', N'True'),
            (N'The peek operation removes the top element of a stack.', N'False'),
            (N'A stack can be implemented using either an array or a linked list.', N'True'),
            -- Data Structures / Trees and Hashing
            (N'How many children can a node of a binary tree have at most?', N'2'),
            (N'What is the top node of a tree called?', N'Root'),
            (N'What is a node with no children called?', N'Leaf'),
            (N'In a binary search tree, where are the values smaller than a node stored?', N'In its left subtree'),
            (N'Which traversal of a binary search tree visits the values in ascending order?', N'In-order'),
            (N'In which order does a pre-order traversal visit the nodes?', N'Root, left, right'),
            (N'What is the average search time in a balanced binary search tree?', N'O(log n)'),
            (N'Which data structure uses a hash function to map keys to positions?', N'Hash table'),
            (N'What is it called when two different keys map to the same position in a hash table?', N'Collision'),
            (N'What is the average lookup time in a hash table with a good hash function?', N'O(1)'),
            (N'Which traversal visits the nodes of a tree level by level using a queue?', N'Level-order (breadth-first)'),
            (N'How many edges does a tree with n nodes have?', N'n - 1'),
            (N'Which sorting algorithm repeatedly swaps adjacent elements that are in the wrong order?', N'Bubble sort'),
            (N'Which search algorithm requires the data to be sorted?', N'Binary search'),
            (N'What is the time complexity of binary search?', N'O(log n)'),
            (N'In a binary search tree, the value of the left child is smaller than the value of its parent.', N'True'),
            (N'A tree can contain cycles.', N'False'),
            (N'Binary search can be applied to an unsorted array.', N'False'),
            (N'Merge sort uses the divide and conquer approach.', N'True'),
            (N'An in-order traversal of a binary search tree returns the values in descending order.', N'False'),
            (N'A hash table can store key-value pairs.', N'True'),
            (N'A tree with n nodes has exactly n edges.', N'False'),
            (N'Every leaf node of a tree has no children.', N'True'),
            (N'Bubble sort is generally faster than merge sort on large lists.', N'False'),
            (N'Keeping a binary search tree balanced keeps its height small.', N'True'),
            -- Networking Basics / Network Models and Protocols
            (N'How many layers does the OSI model have?', N'7'),
            (N'Which OSI layer is responsible for routing packets between networks?', N'Network layer'),
            (N'Which protocol is used to load web pages in a browser?', N'HTTP'),
            (N'Which protocol translates domain names into IP addresses?', N'DNS'),
            (N'Which protocol assigns IP addresses to devices automatically?', N'DHCP'),
            (N'Which transport protocol is connection-oriented and reliable?', N'TCP'),
            (N'Which transport protocol is connectionless and does not guarantee delivery?', N'UDP'),
            (N'Which protocol is used to send email from a client to a mail server?', N'SMTP'),
            (N'What is the default port number of HTTP?', N'80'),
            (N'What is the default port number of HTTPS?', N'443'),
            (N'Which OSI layer deals with MAC addresses?', N'Data link layer'),
            (N'Which protocol is used for secure remote login to another computer?', N'SSH'),
            (N'Which TCP/IP layer contains protocols such as HTTP, FTP and SMTP?', N'Application layer'),
            (N'Which protocol does the ping command use to test connectivity?', N'ICMP'),
            (N'What is the three-way handshake used for?', N'Establishing a TCP connection'),
            (N'TCP guarantees that data arrives in order.', N'True'),
            (N'UDP establishes a connection with a handshake before it sends data.', N'False'),
            (N'DNS translates domain names into IP addresses.', N'True'),
            (N'HTTP sends the data in encrypted form by default.', N'False'),
            (N'The OSI model has seven layers.', N'True'),
            (N'FTP is used to transfer files between computers.', N'True'),
            (N'The transport layer is responsible for the physical cabling of the network.', N'False'),
            (N'SMTP is used for sending email.', N'True'),
            (N'A port number identifies a specific application or service on a host.', N'True'),
            (N'ICMP is mainly used to carry the content of web pages.', N'False'),
            -- Networking Basics / IP Addressing and Devices
            (N'How many bits long is an IPv4 address?', N'32'),
            (N'How many bits long is an IPv6 address?', N'128'),
            (N'Which device connects different networks and forwards packets between them?', N'Router'),
            (N'Which device forwards frames inside a LAN using MAC addresses?', N'Switch'),
            (N'What is the purpose of a subnet mask?', N'To separate the network part from the host part of an IP address'),
            (N'How many usable host addresses does an IPv4 /24 network provide?', N'254'),
            (N'Which of the following is a private IPv4 address?', N'192.168.1.10'),
            (N'Which is the IPv4 loopback address?', N'127.0.0.1'),
            (N'How many bits long is a MAC address?', N'48'),
            (N'Which device sends the data it receives out of all its ports without filtering?', N'Hub'),
            (N'What does a firewall do?', N'Filters network traffic according to rules'),
            (N'What does NAT do?', N'Translates private IP addresses to a public address'),
            (N'Which type of network covers a single building or campus?', N'LAN'),
            (N'What is the default gateway?', N'The router that devices use to reach other networks'),
            (N'In which topology are all devices connected to one central device?', N'Star'),
            (N'A MAC address identifies a network interface card.', N'True'),
            (N'IPv6 addresses are 32 bits long.', N'False'),
            (N'A switch learns MAC addresses so it can forward frames only to the correct port.', N'True'),
            (N'The address 127.0.0.1 refers to the local computer.', N'True'),
            (N'Two devices on the same network can use the same IP address at the same time without problems.', N'False'),
            (N'A router connects different networks.', N'True'),
            (N'A hub is smarter than a switch because it filters the traffic.', N'False'),
            (N'A subnet mask of 255.255.255.0 is the same as /24.', N'True'),
            (N'The default gateway is used to reach devices outside the local network.', N'True'),
            (N'A WAN usually covers a smaller area than a LAN.', N'False')
    ;

    INSERT INTO Model_Answer (Question_ID, Choice_ID)
    SELECT q.Question_ID, c.Choice_ID
    FROM @MA v
    JOIN Question q ON q.Question_Text = v.Question_Text AND q.Question_ID > @FirstNewQ
    JOIN Choice   c ON c.Question_ID   = q.Question_ID
                   AND c.Choice_Text   = v.Correct_Choice;

    /* ============================================================
       4. Validation (everything is rolled back if one check fails)
       ============================================================ */
    IF (SELECT COUNT(*) FROM Question WHERE Question_ID > @FirstNewQ) <> (SELECT COUNT(*) FROM @Q)
        THROW 50592, 'Some questions were not inserted: check the course, topic and question type names.', 1;
    IF (SELECT COUNT(*) FROM Choice WHERE Question_ID > @FirstNewQ) <> (SELECT COUNT(*) FROM @Ch)
        THROW 50598, 'Some choices were not inserted: check that every choice text matches a question text.', 1;
    IF (SELECT COUNT(*) FROM Model_Answer WHERE Question_ID > @FirstNewQ) <> (SELECT COUNT(*) FROM @MA)
        THROW 50599, 'Some model answers were not inserted: check that every model answer matches one of its choices.', 1;
    IF EXISTS (SELECT 1 FROM Question q
               WHERE q.Question_ID > @FirstNewQ
                 AND (SELECT COUNT(*) FROM Model_Answer ma WHERE ma.Question_ID = q.Question_ID) <> 1)
        THROW 50595, 'Every question must have exactly one model answer.', 1;
    IF EXISTS (SELECT 1 FROM Question q
               JOIN Question_Type qt ON qt.Type_ID = q.Type_ID
               WHERE q.Question_ID > @FirstNewQ
                 AND (SELECT COUNT(*) FROM Choice c WHERE c.Question_ID = q.Question_ID)
                     <> CASE WHEN qt.Type_Name = N'MCQ' THEN 4 ELSE 2 END)
        THROW 50596, 'Wrong number of choices: an MCQ must have 4 and a True/False question must have 2.', 1;

    COMMIT TRAN;
    DECLARE @Loaded INT = (SELECT COUNT(*) FROM @Q);
    PRINT CONCAT('Seed loaded: ', @Loaded, ' questions.');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    THROW;
END CATCH
GO
