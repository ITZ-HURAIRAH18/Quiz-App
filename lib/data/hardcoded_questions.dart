import 'dart:math';

import '../models/question_model.dart';

class HardcodedQuestions {
  static final Random _random = Random();

  static const Map<String, Map<String, List<Map<String, dynamic>>>> _questions = {
    'Flutter': {
      'Beginner': [
        {
          'question': 'What is Flutter?',
          'options': ['A web framework', 'A mobile UI toolkit by Google', 'A database', 'An operating system'],
          'correctAnswer': 'A mobile UI toolkit by Google',
          'explanation': 'Flutter is an open-source UI software development kit created by Google.',
        },
        {
          'question': 'Which programming language is used for Flutter development?',
          'options': ['Java', 'Kotlin', 'Dart', 'JavaScript'],
          'correctAnswer': 'Dart',
          'explanation': 'Flutter uses the Dart programming language developed by Google.',
        },
        {
          'question': 'What is the main function in a Flutter app?',
          'options': ['startApp()', 'runApp()', 'main()', 'init()'],
          'correctAnswer': 'main()',
          'explanation': 'The main() function is the entry point of every Flutter application.',
        },
        {
          'question': 'What widget is used to display text in Flutter?',
          'options': ['Label', 'TextView', 'Text', 'StringWidget'],
          'correctAnswer': 'Text',
          'explanation': 'The Text widget is used to display styled text in Flutter.',
        },
        {
          'question': 'What is a StatefulWidget?',
          'options': ['A widget that never changes', 'A widget that can change its state', 'A widget for animations only', 'A widget for network calls'],
          'correctAnswer': 'A widget that can change its state',
          'explanation': 'StatefulWidget can rebuild when its internal state changes.',
        },
        {
          'question': 'What does the pubspec.yaml file do?',
          'options': ['Manages app dependencies', 'Stores user data', 'Configures themes', 'Defines routes'],
          'correctAnswer': 'Manages app dependencies',
          'explanation': 'pubspec.yaml is where you declare dependencies, assets, and app metadata.',
        },
        {
          'question': 'What is a StatelessWidget?',
          'options': ['A widget with mutable state', 'A widget that cannot change once built', 'A widget for forms', 'A widget for lists'],
          'correctAnswer': 'A widget that cannot change once built',
          'explanation': 'StatelessWidget is immutable and cannot change its state after building.',
        },
        {
          'question': 'What widget creates a button with ink splash effect?',
          'options': ['Button', 'FlatButton', 'ElevatedButton', 'ClickButton'],
          'correctAnswer': 'ElevatedButton',
          'explanation': 'ElevatedButton is a Material Design button with elevation and ink splash.',
        },
        {
          'question': 'What does the SizedBox widget do?',
          'options': ['Creates a loading spinner', 'Creates a fixed-size box', 'Creates a scrollable area', 'Creates a button'],
          'correctAnswer': 'Creates a fixed-size box',
          'explanation': 'SizedBox is used to create a box with a specific width and height.',
        },
        {
          'question': 'What is the purpose of the MaterialApp widget?',
          'options': ['To manage databases', 'To wrap the app with Material Design', 'To handle navigation', 'All of the above'],
          'correctAnswer': 'All of the above',
          'explanation': 'MaterialApp wraps the app with Material Design, navigation, theming, and more.',
        },
        {
          'question': 'What is a Scaffold widget?',
          'options': ['A navigation bar', 'A basic layout structure', 'A button', 'A text input'],
          'correctAnswer': 'A basic layout structure',
          'explanation': 'Scaffold provides a basic material design layout structure with app bar, body, etc.',
        },
        {
          'question': 'Which widget is used for vertical scrolling?',
          'options': ['ListView', 'Column', 'Row', 'Stack'],
          'correctAnswer': 'ListView',
          'explanation': 'ListView is a scrollable list of widgets arranged linearly.',
        },
        {
          'question': 'What does the Column widget do?',
          'options': ['Arranges children vertically', 'Arranges children horizontally', 'Stacks children on top of each other', 'Wraps children in a grid'],
          'correctAnswer': 'Arranges children vertically',
          'explanation': 'Column arranges its children in a vertical direction.',
        },
        {
          'question': 'What does the Row widget do?',
          'options': ['Arranges children vertically', 'Arranges children horizontally', 'Creates a new route', 'Displays images'],
          'correctAnswer': 'Arranges children horizontally',
          'explanation': 'Row arranges its children in a horizontal direction.',
        },
        {
          'question': 'What is a Container widget?',
          'options': ['A storage class', 'A widget combining painting, positioning, and sizing', 'A network client', 'A database connector'],
          'correctAnswer': 'A widget combining painting, positioning, and sizing',
          'explanation': 'Container combines common painting, positioning, and sizing widgets.',
        },
        {
          'question': 'How do you add padding to a widget?',
          'options': ['Padding widget', 'Margin property', 'Spacer widget', 'Offset widget'],
          'correctAnswer': 'Padding widget',
          'explanation': 'The Padding widget insets its child by the given padding.',
        },
        {
          'question': 'What is the hot reload feature?',
          'options': ['Restarting the app from scratch', 'Injecting code changes without restart', 'Rebuilding the database', 'Clearing the cache'],
          'correctAnswer': 'Injecting code changes without restart',
          'explanation': 'Hot reload injects source code changes into the running Dart VM in milliseconds.',
        },
        {
          'question': 'What is the icon widget used for?',
          'options': ['Displaying Material Design icons', 'Creating app icons', 'Image icons', 'File icons'],
          'correctAnswer': 'Displaying Material Design icons',
          'explanation': 'The Icon widget displays Material Design icons in your app.',
        },
        {
          'question': 'What does the Center widget do?',
          'options': ['Centers its child', 'Centers text only', 'Aligns to top', 'Creates a column'],
          'correctAnswer': 'Centers its child',
          'explanation': 'Center positions its child in the center of available space.',
        },
        {
          'question': 'What is the build method in a widget?',
          'options': ['A lifecycle method that returns a widget tree', 'A method to build APK', 'A method to fetch data', 'A method to handle clicks'],
          'correctAnswer': 'A lifecycle method that returns a widget tree',
          'explanation': "The build() method describes the part of the UI represented by this widget.",
        },
      ],
      'Intermediate': [
        {
          'question': 'What is Provider in Flutter?',
          'options': ['A state management solution', 'A widget', 'A database', 'A network library'],
          'correctAnswer': 'A state management solution',
          'explanation': 'Provider is a popular state management library for Flutter.',
        },
        {
          'question': 'What does the StreamBuilder widget do?',
          'options': ['Builds UI from a stream of data', 'Creates a network stream', 'Builds forms', 'Creates animations'],
          'correctAnswer': 'Builds UI from a stream of data',
          'explanation': 'StreamBuilder rebuilds its UI whenever a new event is emitted by a stream.',
        },
        {
          'question': 'What is the purpose of the initState method?',
          'options': ['Called when widget is first created', 'Called when widget is disposed', 'Called when state changes', 'Called on every rebuild'],
          'correctAnswer': 'Called when widget is first created',
          'explanation': 'initState() is called once when the stateful widget is inserted into the tree.',
        },
        {
          'question': 'What is the difference between final and const in Dart?',
          'options': ['Same thing', 'Const is compile-time, final is runtime', 'Final is compile-time, const is runtime', 'Both are mutable'],
          'correctAnswer': 'Const is compile-time, final is runtime',
          'explanation': 'const is resolved at compile time, final is set at runtime and cannot be reassigned.',
        },
        {
          'question': 'What is Navigator in Flutter?',
          'options': ['A GPS widget', 'A widget for managing routes', 'A file explorer', 'A UI layout'],
          'correctAnswer': 'A widget for managing routes',
          'explanation': 'Navigator manages a stack of Route objects and provides navigation methods.',
        },
        {
          'question': 'What is an InheritedWidget?',
          'options': ['A widget that passes data down the tree', 'A widget for inheritance', 'A class for models', 'A database widget'],
          'correctAnswer': 'A widget that passes data down the tree',
          'explanation': 'InheritedWidget efficiently propagates information down the widget tree.',
        },
        {
          'question': 'What does the Expanded widget do?',
          'options': ['Expands a child in a Row or Column', 'Expands the screen', 'Creates a popup', 'Enlarges text'],
          'correctAnswer': 'Expands a child in a Row or Column',
          'explanation': 'Expanded widget expands a child of a Row, Column, or Flex to fill available space.',
        },
        {
          'question': 'What is a Route in Flutter?',
          'options': ['A page or screen', 'A network path', 'A file path', 'A database query'],
          'correctAnswer': 'A page or screen',
          'explanation': 'A Route represents a screen or page in a Flutter app\'s navigation stack.',
        },
        {
          'question': 'How do you handle HTTP requests in Flutter?',
          'options': ['http package', 'dio package', 'Both http and dio', 'Only native code'],
          'correctAnswer': 'Both http and dio',
          'explanation': 'Both the http package and dio package are commonly used for HTTP requests.',
        },
        {
          'question': 'What is a PageView widget?',
          'options': ['A scrollable list that works page by page', 'A text viewer', 'A PDF reader', 'A browser widget'],
          'correctAnswer': 'A scrollable list that works page by page',
          'explanation': 'PageView creates a scrollable list that works page by page with swipe gestures.',
        },
        {
          'question': 'What is a GlobalKey used for?',
          'options': ['Accessing widget state from outside', 'Encryption', 'Database key', 'API key'],
          'correctAnswer': 'Accessing widget state from outside',
          'explanation': 'GlobalKey allows accessing the state of a widget from outside its parent.',
        },
        {
          'question': 'What does the Form widget do?',
          'options': ['Handles form validation and submission', 'Creates a document', 'Generates HTML', 'Creates a login screen'],
          'correctAnswer': 'Handles form validation and submission',
          'explanation': 'Form widget provides form validation, submission, and state management.',
        },
        {
          'question': 'What is the FutureBuilder widget?',
          'options': ['Builds UI based on a Future state', 'Builds forms', 'Builds buttons', 'Creates animations'],
          'correctAnswer': 'Builds UI based on a Future state',
          'explanation': 'FutureBuilder builds itself based on the latest snapshot of a Future.',
        },
        {
          'question': 'What is the AnimatedContainer widget?',
          'options': ['A container with animated properties', 'An animated icon', 'A loading animation', 'A slide transition'],
          'correctAnswer': 'A container with animated properties',
          'explanation': 'AnimatedContainer smoothly animates changes to its properties over time.',
        },
        {
          'question': 'What is the purpose of the dispose method?',
          'options': ['Clean up resources when widget is removed', 'Dispose of garbage', 'Delete files', 'Close the app'],
          'correctAnswer': 'Clean up resources when widget is removed',
          'explanation': 'dispose() is called when the widget is removed from the tree permanently.',
        },
      ],
      'Advanced': [
        {
          'question': 'What is BLoC pattern in Flutter?',
          'options': ['A state management pattern using streams', 'A networking library', 'A database ORM', 'A testing framework'],
          'correctAnswer': 'A state management pattern using streams',
          'explanation': 'BLoC (Business Logic Component) uses streams to separate business logic from UI.',
        },
        {
          'question': 'What is the purpose of a RenderObject?',
          'options': ['Handles painting and layout', 'Manages state', 'Handles navigation', 'Stores data'],
          'correctAnswer': 'Handles painting and layout',
          'explanation': 'RenderObject is the core class in the rendering pipeline for layout and painting.',
        },
        {
          'question': 'What is an Isolate in Dart?',
          'options': ['A concurrent execution unit with its own memory', 'A UI component', 'A database', 'A network connection'],
          'correctAnswer': 'A concurrent execution unit with its own memory',
          'explanation': 'Isolates are independent workers that run in parallel with their own memory.',
        },
        {
          'question': 'What does the compute function do?',
          'options': ['Runs a function in a separate isolate', 'Performs math calculations', 'Optimizes code', 'Compiles the app'],
          'correctAnswer': 'Runs a function in a separate isolate',
          'explanation': 'The compute function spawns an isolate and runs a callback on it.',
        },
        {
          'question': 'What is Flutter\'s rendering pipeline order?',
          'options': ['Build → Layout → Paint → Composite', 'Paint → Layout → Build', 'Layout → Build → Paint', 'Composite → Build → Paint'],
          'correctAnswer': 'Build → Layout → Paint → Composite',
          'explanation': 'The rendering pipeline follows Build, Layout, Paint, and Composite phases.',
        },
        {
          'question': 'What is a CustomPainter?',
          'options': ['A widget for custom painting', 'A theme customizer', 'A font loader', 'An image editor'],
          'correctAnswer': 'A widget for custom painting',
          'explanation': 'CustomPainter allows you to create custom graphics and drawings on a canvas.',
        },
        {
          'question': 'What is the Element tree in Flutter?',
          'options': ['A configuration tree that manages widgets', 'A database tree', 'A file system', 'A navigation tree'],
          'correctAnswer': 'A configuration tree that manages widgets',
          'explanation': 'The Element tree sits between the Widget tree and RenderObject tree in Flutter.',
        },
        {
          'question': 'What is a Key in Flutter and when is it used?',
          'options': ['Preserves widget state when moving in the tree', 'A database key', 'An API key', 'An encryption key'],
          'correctAnswer': 'Preserves widget state when moving in the tree',
          'explanation': 'Keys help Flutter identify which widgets have changed and preserve state.',
        },
        {
          'question': 'What does the RepaintBoundary widget do?',
          'options': ['Isolates a part of the tree for separate repainting', 'Repaints the entire app', 'Creates boundary lines', 'Limits painting area'],
          'correctAnswer': 'Isolates a part of the tree for separate repainting',
          'explanation': 'RepaintBoundary creates a separate rendering layer for performance optimization.',
        },
        {
          'question': 'What is Method Channel in Flutter?',
          'options': ['Communication bridge between Dart and native code', 'A navigation channel', 'A state management tool', 'A database connector'],
          'correctAnswer': 'Communication bridge between Dart and native code',
          'explanation': 'Method Channel enables calling native (Android/iOS) code from Dart code.',
        },
      ],
    },
    'Dart': {
      'Beginner': [
        {
          'question': 'What is Dart?',
          'options': ['A programming language by Google', 'A database', 'A web server', 'A UI framework'],
          'correctAnswer': 'A programming language by Google',
          'explanation': 'Dart is a client-optimized programming language developed by Google.',
        },
        {
          'question': 'How do you declare a variable in Dart?',
          'options': ['var name', 'let name', 'const name', 'int name'],
          'correctAnswer': 'var name',
          'explanation': 'Use `var` to declare a variable with type inference in Dart.',
        },
        {
          'question': 'What is the correct syntax for a function in Dart?',
          'options': ['void myFunc() {}', 'function myFunc() {}', 'def myFunc() {}', 'func myFunc() {}'],
          'correctAnswer': 'void myFunc() {}',
          'explanation': 'Functions in Dart are declared with return type, name, and parameters.',
        },
        {
          'question': 'What is null safety in Dart?',
          'options': ['Variables cannot be null by default', 'Variables are always null', 'Null is not allowed anywhere', 'Only strings can be null'],
          'correctAnswer': 'Variables cannot be null by default',
          'explanation': 'With null safety, variables are non-nullable by default unless explicitly marked with ?.',
        },
        {
          'question': 'What does the `??` operator do?',
          'options': ['Returns left if non-null, else right', 'Returns both values', 'Compares two values', 'Adds two values'],
          'correctAnswer': 'Returns left if non-null, else right',
          'explanation': 'The `??` operator returns the left operand if it is non-null, otherwise the right operand.',
        },
        {
          'question': 'What is a List in Dart?',
          'options': ['An ordered collection of elements', 'A key-value pair collection', 'A set of unique items', 'A database table'],
          'correctAnswer': 'An ordered collection of elements',
          'explanation': 'A List is an ordered collection of objects that allows duplicates.',
        },
        {
          'question': 'What is a Map in Dart?',
          'options': ['A collection of key-value pairs', 'A ordered list', 'A function', 'A class'],
          'correctAnswer': 'A collection of key-value pairs',
          'explanation': 'A Map is a collection of key-value pairs where each key is unique.',
        },
        {
          'question': 'How do you define a class in Dart?',
          'options': ['class MyClass {}', 'struct MyClass {}', 'object MyClass {}', 'define MyClass {}'],
          'correctAnswer': 'class MyClass {}',
          'explanation': 'Classes in Dart are defined using the `class` keyword followed by the class name.',
        },
        {
          'question': 'What does `final` keyword do?',
          'options': ['Sets a variable only once at runtime', 'Makes a variable constant', 'Makes a variable public', 'Deletes a variable'],
          'correctAnswer': 'Sets a variable only once at runtime',
          'explanation': 'A `final` variable can be set only once, determined at runtime.',
        },
        {
          'question': 'What is a constructor in Dart?',
          'options': ['A special method to create objects', 'A method to destroy objects', 'A getter method', 'A setter method'],
          'correctAnswer': 'A special method to create objects',
          'explanation': 'A constructor is a special method that creates and initializes an object.',
        },
        {
          'question': 'What does the `print()` function do?',
          'options': ['Outputs text to the console', 'Prints to a printer', 'Saves to a file', 'Displays a dialog'],
          'correctAnswer': 'Outputs text to the console',
          'explanation': 'The `print()` function outputs a string representation to the console.',
        },
        {
          'question': 'What is a comment in Dart?',
          'options': ['Non-executable text for documentation', 'A command to execute', 'A variable', 'A data type'],
          'correctAnswer': 'Non-executable text for documentation',
          'explanation': 'Comments are lines of code ignored by the compiler, used for documentation.',
        },
        {
          'question': 'What is the `int` type in Dart?',
          'options': ['Integer numbers', 'Decimal numbers', 'Text strings', 'Boolean values'],
          'correctAnswer': 'Integer numbers',
          'explanation': 'The `int` type represents whole numbers without decimal points.',
        },
        {
          'question': 'What is the `double` type in Dart?',
          'options': ['Floating-point numbers', 'Whole numbers', 'Text', 'Booleans'],
          'correctAnswer': 'Floating-point numbers',
          'explanation': 'The `double` type represents 64-bit floating-point numbers with decimal points.',
        },
        {
          'question': 'What is the `bool` type in Dart?',
          'options': ['Boolean values true/false', 'Binary data', 'Text data', 'Numeric data'],
          'correctAnswer': 'Boolean values true/false',
          'explanation': 'The `bool` type represents Boolean values - true or false.',
        },
      ],
      'Intermediate': [
        {
          'question': 'What is a mixin in Dart?',
          'options': ['A way to reuse code in multiple classes', 'A type of variable', 'A database connector', 'A UI component'],
          'correctAnswer': 'A way to reuse code in multiple classes',
          'explanation': 'Mixins allow code reuse across multiple class hierarchies without inheritance.',
        },
        {
          'question': 'What is an async function in Dart?',
          'options': ['A function that runs asynchronously', 'A function that runs synchronously', 'A function with no return', 'A recursive function'],
          'correctAnswer': 'A function that runs asynchronously',
          'explanation': 'An async function performs asynchronous operations using await and returns a Future.',
        },
        {
          'question': 'What is a Stream in Dart?',
          'options': ['A sequence of asynchronous events', 'A network connection', 'A file stream', 'A data buffer'],
          'correctAnswer': 'A sequence of asynchronous events',
          'explanation': 'A Stream provides an asynchronous sequence of data events over time.',
        },
        {
          'question': 'What is the `as` keyword used for?',
          'options': ['Type casting', 'Assignment', 'Addition', 'Alias import'],
          'correctAnswer': 'Type casting',
          'explanation': 'The `as` keyword is used for type casting in Dart.',
        },
        {
          'question': 'What is an extension in Dart?',
          'options': ['Adds functionality to existing types', 'Extends a class', 'Creates a new class', 'Extends a function'],
          'correctAnswer': 'Adds functionality to existing types',
          'explanation': 'Extensions allow you to add new methods and properties to any existing type.',
        },
        {
          'question': 'What is `factory` keyword in a constructor?',
          'options': ['Creates a factory constructor that can return subtypes', 'Creates objects from factories', 'Manufactures widgets', 'Creates singletons only'],
          'correctAnswer': 'Creates a factory constructor that can return subtypes',
          'explanation': 'A factory constructor can return instances of subclasses or cached objects.',
        },
        {
          'question': 'What is a typedef in Dart?',
          'options': ['Creates an alias for a function type', 'Defines a new type', 'Creates a variable', 'Declares a constant'],
          'correctAnswer': 'Creates an alias for a function type',
          'explanation': 'A typedef provides a type alias for function types for better readability.',
        },
        {
          'question': 'What is the `late` keyword?',
          'options': ['Defers initialization of a non-nullable variable', 'Creates a late-binding', 'Delays execution', 'Lazy loads data'],
          'correctAnswer': 'Defers initialization of a non-nullable variable',
          'explanation': 'The `late` keyword allows deferring initialization of non-nullable variables.',
        },
        {
          'question': 'What is a Future in Dart?',
          'options': ['Represents a potential value or error in async operations', 'A time machine', 'A scheduler', 'A database operation'],
          'correctAnswer': 'Represents a potential value or error in async operations',
          'explanation': 'A Future represents the result of an asynchronous operation that may complete later.',
        },
        {
          'question': 'What is the cascade notation `..`?',
          'options': ['Allows multiple operations on the same object', 'Creates a waterfall', 'Chains futures', 'Accesses nested properties'],
          'correctAnswer': 'Allows multiple operations on the same object',
          'explanation': 'Cascade notation `..` allows performing multiple operations on the same object.',
        },
        {
          'question': 'What does `?.` operator do?',
          'options': ['Safe access to nullable objects', 'Null check', 'Null assignment', 'Null conversion'],
          'correctAnswer': 'Safe access to nullable objects',
          'explanation': 'The `?.` operator accesses a property only if the object is non-null.',
        },
        {
          'question': 'What is an abstract class in Dart?',
          'options': ['A class that cannot be instantiated directly', 'A class with only abstract methods', 'A concrete class', 'A static class'],
          'correctAnswer': 'A class that cannot be instantiated directly',
          'explanation': 'Abstract classes cannot be instantiated and are meant to be extended by subclasses.',
        },
        {
          'question': 'What is the `super` keyword?',
          'options': ['Refers to the parent class', 'Refers to the current class', 'Refers to a static method', 'Refers to a singleton'],
          'correctAnswer': 'Refers to the parent class',
          'explanation': 'The `super` keyword is used to refer to the immediate parent class.',
        },
        {
          'question': 'What does the `is` keyword do?',
          'options': ['Type check at runtime', 'Creates an instance', 'Checks equality', 'Checks existence'],
          'correctAnswer': 'Type check at runtime',
          'explanation': 'The `is` keyword checks if an object is an instance of a specific type at runtime.',
        },
        {
          'question': 'What is the spread operator `...`?',
          'options': ['Expands a collection into individual elements', 'Creates a range', 'Copies an object', 'Spreads a function'],
          'correctAnswer': 'Expands a collection into individual elements',
          'explanation': 'The spread operator `...` inserts all elements of a collection into another.',
        },
      ],
    },
    'Python': {
      'Beginner': [
        {
          'question': 'What is Python?',
          'options': ['A programming language', 'A snake species', 'A database', 'An operating system'],
          'correctAnswer': 'A programming language',
          'explanation': 'Python is a high-level, interpreted programming language known for readability.',
        },
        {
          'question': 'How do you print output in Python?',
          'options': ['print()', 'echo()', 'console.log()', 'printf()'],
          'correctAnswer': 'print()',
          'explanation': 'The print() function outputs text to the console in Python.',
        },
        {
          'question': 'How do you create a list in Python?',
          'options': ['[1, 2, 3]', '{1, 2, 3}', '(1, 2, 3)', '<1, 2, 3>'],
          'correctAnswer': '[1, 2, 3]',
          'explanation': 'Lists in Python are created using square brackets [].',
        },
        {
          'question': 'What is a dictionary in Python?',
          'options': ['A key-value pair collection', 'An ordered list', 'A set of words', 'A text file'],
          'correctAnswer': 'A key-value pair collection',
          'explanation': 'A dictionary stores key-value pairs and is created with curly braces {}.',
        },
        {
          'question': 'What is the correct way to define a function in Python?',
          'options': ['def myFunc():', 'function myFunc():', 'func myFunc():', 'define myFunc():'],
          'correctAnswer': 'def myFunc():',
          'explanation': 'Functions in Python are defined using the `def` keyword.',
        },
        {
          'question': 'What is a for loop used for?',
          'options': ['Iterating over a sequence', 'While condition looping', 'Infinite looping', 'Recursion'],
          'correctAnswer': 'Iterating over a sequence',
          'explanation': 'A for loop is used to iterate over a sequence like a list, tuple, or string.',
        },
      ],
      'Intermediate': [
        {
          'question': 'What is a lambda function in Python?',
          'options': ['A small anonymous function', 'A large function', 'A recursive function', 'A class method'],
          'correctAnswer': 'A small anonymous function',
          'explanation': 'Lambda functions are small anonymous functions defined with the lambda keyword.',
        },
        {
          'question': 'What does the `self` keyword represent in Python?',
          'options': ['The instance of the class', 'The class itself', 'A static method', 'A global variable'],
          'correctAnswer': 'The instance of the class',
          'explanation': '`self` represents the current instance of a class in Python methods.',
        },
        {
          'question': 'What is a decorator in Python?',
          'options': ['A function that modifies another function', 'A design pattern', 'A class type', 'A variable modifier'],
          'correctAnswer': 'A function that modifies another function',
          'explanation': 'Decorators allow wrapping a function to extend its behavior without modifying it.',
        },
        {
          'question': 'What is a generator in Python?',
          'options': ['A function that yields values lazily', 'A random number creator', 'A file reader', 'A list creator'],
          'correctAnswer': 'A function that yields values lazily',
          'explanation': 'Generators use yield to produce a sequence of values lazily, one at a time.',
        },
      ],
      'Advanced': [
        {
          'question': 'What is the Global Interpreter Lock (GIL)?',
          'options': ['A mutex that protects Python objects', 'A security feature', 'A file lock', 'A database lock'],
          'correctAnswer': 'A mutex that protects Python objects',
          'explanation': 'The GIL is a mutex that allows only one thread to execute Python bytecode at a time.',
        },
        {
          'question': 'What are metaclasses in Python?',
          'options': ['Classes of classes that control class creation', 'Meta data classes', 'Abstract classes', 'Static classes'],
          'correctAnswer': 'Classes of classes that control class creation',
          'explanation': 'Metaclasses define the behavior of other classes, controlling their creation.',
        },
        {
          'question': 'What is the purpose of `__slots__` in Python?',
          'options': ['Reduces memory usage by preventing __dict__ creation', 'Creates class slots', 'Defines methods', 'Allocates memory'],
          'correctAnswer': 'Reduces memory usage by preventing __dict__ creation',
          'explanation': '`__slots__` reduces memory by preventing the creation of a per-instance __dict__.',
        },
        {
          'question': 'What is monkey patching in Python?',
          'options': ['Dynamically modifying classes at runtime', 'A testing technique', 'A debugging method', 'A design pattern'],
          'correctAnswer': 'Dynamically modifying classes at runtime',
          'explanation': 'Monkey patching refers to dynamically modifying classes or modules at runtime.',
        },
      ],
    },
    'JavaScript': {
      'Beginner': [
        {
          'question': 'What is JavaScript?',
          'options': ['A programming language for web', 'A markup language', 'A database', 'A style sheet'],
          'correctAnswer': 'A programming language for web',
          'explanation': 'JavaScript is a programming language primarily used for web development.',
        },
        {
          'question': 'How do you declare a variable in JavaScript?',
          'options': ['let x = 5', 'var x = 5', 'const x = 5', 'All of the above'],
          'correctAnswer': 'All of the above',
          'explanation': 'Variables in JavaScript can be declared using let, var, or const.',
        },
        {
          'question': 'What does `console.log()` do?',
          'options': ['Outputs to browser console', 'Logs to a file', 'Creates a log entry', 'Sends a network request'],
          'correctAnswer': 'Outputs to browser console',
          'explanation': 'console.log() prints output to the browser\'s developer console.',
        },
        {
          'question': 'What is an array in JavaScript?',
          'options': ['An ordered collection of values', 'A key-value store', 'A function', 'An object'],
          'correctAnswer': 'An ordered collection of values',
          'explanation': 'An array is an ordered collection that can hold multiple values.',
        },
        {
          'question': 'What is a function in JavaScript?',
          'options': ['A reusable block of code', 'A variable', 'An object', 'A loop'],
          'correctAnswer': 'A reusable block of code',
          'explanation': 'A function is a reusable block of code designed to perform a particular task.',
        },
        {
          'question': 'What does `typeof` operator return?',
          'options': ['The data type of a value', 'The value itself', 'The variable name', 'The memory address'],
          'correctAnswer': 'The data type of a value',
          'explanation': 'The typeof operator returns a string indicating the type of the operand.',
        },
        {
          'question': 'What is a boolean in JavaScript?',
          'options': ['True or false value', 'A number', 'A string', 'An object'],
          'correctAnswer': 'True or false value',
          'explanation': 'A boolean represents a logical value of true or false.',
        },
        {
          'question': 'What does `===` mean in JavaScript?',
          'options': ['Strict equality (value and type)', 'Value equality only', 'Assignment', 'Approximately equal'],
          'correctAnswer': 'Strict equality (value and type)',
          'explanation': '`===` compares both value and type without type coercion.',
        },
        {
          'question': 'How do you write a comment in JavaScript?',
          'options': ['// This is a comment', '# This is a comment', '<!-- This is a comment -->', '/* This is a comment'],
          'correctAnswer': '// This is a comment',
          'explanation': 'Single-line comments in JavaScript start with //.',
        },
        {
          'question': 'What is an object in JavaScript?',
          'options': ['A collection of properties with key-value pairs', 'A function', 'An array', 'A string'],
          'correctAnswer': 'A collection of properties with key-value pairs',
          'explanation': 'An object is a collection of properties defined as key-value pairs.',
        },
      ],
      'Intermediate': [
        {
          'question': 'What is a Promise in JavaScript?',
          'options': ['Represents an async operation result', 'A guaranteed value', 'A function type', 'A callback pattern'],
          'correctAnswer': 'Represents an async operation result',
          'explanation': 'A Promise represents the eventual completion or failure of an asynchronous operation.',
        },
        {
          'question': 'What is closure in JavaScript?',
          'options': ['A function with access to its outer scope', 'A closed function', 'A loop construct', 'A data structure'],
          'correctAnswer': 'A function with access to its outer scope',
          'explanation': 'A closure is a function that retains access to its outer lexical scope.',
        },
        {
          'question': 'What is the event loop?',
          'options': ['Handles async callbacks in JavaScript', 'A UI event handler', 'A loop construct', 'A DOM event'],
          'correctAnswer': 'Handles async callbacks in JavaScript',
          'explanation': 'The event loop manages the execution of asynchronous callbacks in JavaScript.',
        },
        {
          'question': 'What is prototype inheritance?',
          'options': ['Objects inherit from other objects via prototype chain', 'Class-based inheritance', 'Function inheritance', 'Copy inheritance'],
          'correctAnswer': 'Objects inherit from other objects via prototype chain',
          'explanation': 'JavaScript uses prototypal inheritance where objects inherit from prototypes.',
        },
        {
          'question': 'What does `this` keyword refer to in a function?',
          'options': ['Depends on how the function is called', 'Always the global object', 'Always the function itself', 'The parent object'],
          'correctAnswer': 'Depends on how the function is called',
          'explanation': 'The value of `this` is determined by how a function is invoked (runtime context).',
        },
        {
          'question': 'What is destructuring in JavaScript?',
          'options': ['Extracting values from arrays/objects', 'Destroying variables', 'Restructuring code', 'Deleting properties'],
          'correctAnswer': 'Extracting values from arrays/objects',
          'explanation': 'Destructuring syntax unpacks values from arrays or properties from objects.',
        },
        {
          'question': 'What is the spread operator?',
          'options': ['Expands iterables into individual elements', 'Splits strings', 'Copies objects', 'All of the above'],
          'correctAnswer': 'All of the above',
          'explanation': 'The spread operator (...) expands iterables into individual elements.',
        },
        {
          'question': 'What is async/await?',
          'options': ['Syntactic sugar for Promises', 'A new data type', 'A loop construct', 'An event handler'],
          'correctAnswer': 'Syntactic sugar for Promises',
          'explanation': 'async/await provides a cleaner syntax for working with Promises.',
        },
        {
          'question': 'What is a callback function?',
          'options': ['A function passed as an argument to another function', 'A returned function', 'A called function', 'A recursive function'],
          'correctAnswer': 'A function passed as an argument to another function',
          'explanation': 'A callback is a function passed into another function as an argument.',
        },
        {
          'question': 'What is the DOM?',
          'options': ['Document Object Model - interface for web documents', 'A data format', 'A function type', 'A CSS property'],
          'correctAnswer': 'Document Object Model - interface for web documents',
          'explanation': 'The DOM is a programming interface for HTML and XML documents.',
        },
      ],
    },
    'React': {
      'Beginner': [
        {
          'question': 'What is React?',
          'options': ['A JavaScript library for building UIs', 'A backend framework', 'A database', 'A CSS framework'],
          'correctAnswer': 'A JavaScript library for building UIs',
          'explanation': 'React is a JavaScript library developed by Facebook for building user interfaces.',
        },
        {
          'question': 'What is JSX?',
          'options': ['A syntax extension for JavaScript that looks like HTML', 'A new language', 'A CSS preprocessor', 'A database query language'],
          'correctAnswer': 'A syntax extension for JavaScript that looks like HTML',
          'explanation': 'JSX allows writing HTML-like syntax directly in JavaScript code.',
        },
        {
          'question': 'What is a React component?',
          'options': ['A reusable UI piece', 'A function', 'A class', 'All of the above'],
          'correctAnswer': 'All of the above',
          'explanation': 'Components are reusable pieces of UI that can be functions or classes.',
        },
        {
          'question': 'What is state in React?',
          'options': ['Data that can change over time in a component', 'A CSS state', 'A server state', 'A component name'],
          'correctAnswer': 'Data that can change over time in a component',
          'explanation': 'State is data managed within a component that can change over time.',
        },
        {
          'question': 'What are props in React?',
          'options': ['Properties passed from parent to child component', 'Properties of CSS', 'Database properties', 'Component methods'],
          'correctAnswer': 'Properties passed from parent to child component',
          'explanation': 'Props (properties) are read-only data passed from parent to child components.',
        },
        {
          'question': 'What is the useState hook used for?',
          'options': ['Adding state to functional components', 'Fetching data', 'Handling forms', 'Styling components'],
          'correctAnswer': 'Adding state to functional components',
          'explanation': 'useState is a React Hook that allows functional components to have state.',
        },
        {
          'question': 'What is the useEffect hook?',
          'options': ['Handles side effects in functional components', 'Creates effects', 'Styles components', 'Defines routes'],
          'correctAnswer': 'Handles side effects in functional components',
          'explanation': 'useEffect performs side effects like data fetching, subscriptions, or DOM manipulation.',
        },
        {
          'question': 'What is a key prop in React lists?',
          'options': ['Uniquely identifies list items for efficient updates', 'A database key', 'An API key', 'A CSS key'],
          'correctAnswer': 'Uniquely identifies list items for efficient updates',
          'explanation': 'Keys help React identify which items have changed, added, or removed in lists.',
        },
        {
          'question': 'What is the virtual DOM?',
          'options': ['A lightweight copy of the real DOM for performance', 'A fake DOM', 'A browser feature', 'A server-side DOM'],
          'correctAnswer': 'A lightweight copy of the real DOM for performance',
          'explanation': 'The virtual DOM is a lightweight JavaScript representation of the actual DOM.',
        },
        {
          'question': 'What is a React Fragment?',
          'options': ['Groups multiple elements without adding extra nodes', 'A code fragment', 'A component fragment', 'A page fragment'],
          'correctAnswer': 'Groups multiple elements without adding extra nodes',
          'explanation': 'Fragments let you group a list of children without adding extra DOM nodes.',
        },
      ],
      'Intermediate': [
        {
          'question': 'What is Redux?',
          'options': ['A state management library for JavaScript apps', 'A React component', 'A CSS framework', 'A testing tool'],
          'correctAnswer': 'A state management library for JavaScript apps',
          'explanation': 'Redux is a predictable state container for JavaScript applications.',
        },
        {
          'question': 'What is a reducer in Redux?',
          'options': ['A pure function that returns new state', 'A component', 'An action creator', 'A middleware'],
          'correctAnswer': 'A pure function that returns new state',
          'explanation': 'A reducer is a pure function that takes current state and an action, then returns new state.',
        },
        {
          'question': 'What is middleware in Redux?',
          'options': ['Provides a way to interact with dispatched actions', 'A database layer', 'A UI component', 'A routing library'],
          'correctAnswer': 'Provides a way to interact with dispatched actions',
          'explanation': 'Middleware intercepts dispatched actions and can modify, delay, or log them.',
        },
        {
          'question': 'What is the Context API in React?',
          'options': ['A way to share data without prop drilling', 'A state management tool', 'A database API', 'A routing API'],
          'correctAnswer': 'A way to share data without prop drilling',
          'explanation': 'Context API provides a way to share data across the component tree without passing props.',
        },
        {
          'question': 'What is React Router?',
          'options': ['A routing library for React applications', 'A network router', 'A URL parser', 'A navigation bar'],
          'correctAnswer': 'A routing library for React applications',
          'explanation': 'React Router is a standard library for routing in React applications.',
        },
        {
          'question': 'What is a higher-order component (HOC)?',
          'options': ['A function that takes a component and returns a new component', 'A parent component', 'A class component', 'A functional component'],
          'correctAnswer': 'A function that takes a component and returns a new component',
          'explanation': 'An HOC is a function that takes a component and returns an enhanced component.',
        },
        {
          'question': 'What is the useRef hook?',
          'options': ['Creates mutable references to DOM elements or values', 'Creates references to files', 'Defines variables', 'Creates routes'],
          'correctAnswer': 'Creates mutable references to DOM elements or values',
          'explanation': 'useRef returns a mutable ref object whose .current property persists across renders.',
        },
        {
          'question': 'What is code splitting in React?',
          'options': ['Splitting code into smaller bundles for lazy loading', 'Splitting components', 'Code formatting', 'Debugging code'],
          'correctAnswer': 'Splitting code into smaller bundles for lazy loading',
          'explanation': 'Code splitting allows lazy-loading parts of the app to improve performance.',
        },
      ],
    },
    'NodeJS': {
      'Beginner': [
        {
          'question': 'What is Node.js?',
          'options': ['A JavaScript runtime built on V8 engine', 'A web framework', 'A database', 'A CSS framework'],
          'correctAnswer': 'A JavaScript runtime built on V8 engine',
          'explanation': 'Node.js is a JavaScript runtime built on Chrome\'s V8 JavaScript engine.',
        },
        {
          'question': 'What is npm?',
          'options': ['Node package manager', 'Node process manager', 'Node project manager', 'Node performance manager'],
          'correctAnswer': 'Node package manager',
          'explanation': 'npm is the default package manager for Node.js.',
        },
        {
          'question': 'What is Express.js?',
          'options': ['A web framework for Node.js', 'A database', 'A CSS library', 'A testing tool'],
          'correctAnswer': 'A web framework for Node.js',
          'explanation': 'Express is a minimal and flexible Node.js web application framework.',
        },
        {
          'question': 'What is the require function?',
          'options': ['Loads modules in Node.js', 'Requires authentication', 'Requests data', 'Creates requirements'],
          'correctAnswer': 'Loads modules in Node.js',
          'explanation': 'require() is used to import modules, JSON files, and local files in Node.js.',
        },
        {
          'question': 'What is the module.exports object?',
          'options': ['Exports functions and objects from a module', 'Exports files', 'Creates a new module', 'Imports modules'],
          'correctAnswer': 'Exports functions and objects from a module',
          'explanation': 'module.exports defines what a module exports for other modules to consume.',
        },
        {
          'question': 'What is a callback in Node.js?',
          'options': ['A function called after an async operation', 'A Node.js function', 'A system call', 'A loop'],
          'correctAnswer': 'A function called after an async operation',
          'explanation': 'Callbacks are functions called after asynchronous operations complete.',
        },
        {
          'question': 'What is the event emitter in Node.js?',
          'options': ['A pattern for handling events', 'A DOM event', 'A user event', 'A click handler'],
          'correctAnswer': 'A pattern for handling events',
          'explanation': 'EventEmitter is a Node.js class for handling custom events.',
        },
        {
          'question': 'What is the fs module used for?',
          'options': ['File system operations', 'Function scheduling', 'Form submission', 'Feature selection'],
          'correctAnswer': 'File system operations',
          'explanation': 'The fs module provides APIs for interacting with the file system.',
        },
        {
          'question': 'What is the path module?',
          'options': ['Utilities for working with file paths', 'A routing module', 'A navigation module', 'A URL parser'],
          'correctAnswer': 'Utilities for working with file paths',
          'explanation': 'The path module provides utilities for working with file and directory paths.',
        },
        {
          'question': 'What is middleware in Express?',
          'options': ['Functions that execute during request/response cycle', 'A database layer', 'A security layer', 'A network layer'],
          'correctAnswer': 'Functions that execute during request/response cycle',
          'explanation': 'Middleware functions have access to request and response objects in Express.',
        },
      ],
    },
    'Cyber Security': {
      'Beginner': [
        {
          'question': 'What is phishing?',
          'options': ['A social engineering attack to steal data', 'A type of fishing', 'A programming technique', 'A network protocol'],
          'correctAnswer': 'A social engineering attack to steal data',
          'explanation': 'Phishing is a cyber attack that uses disguised emails or messages to steal sensitive data.',
        },
        {
          'question': 'What is a strong password?',
          'options': ['A mix of letters, numbers, and symbols with length', 'Your birthday', 'Your pet\'s name', '123456'],
          'correctAnswer': 'A mix of letters, numbers, and symbols with length',
          'explanation': 'Strong passwords include uppercase, lowercase, numbers, symbols, and sufficient length.',
        },
        {
          'question': 'What is malware?',
          'options': ['Malicious software designed to harm systems', 'A type of hardware', 'A security tool', 'An antivirus'],
          'correctAnswer': 'Malicious software designed to harm systems',
          'explanation': 'Malware is any software intentionally designed to cause damage to a system.',
        },
        {
          'question': 'What is two-factor authentication (2FA)?',
          'options': ['A second layer of security for login', 'Two passwords', 'Two accounts', 'Two devices'],
          'correctAnswer': 'A second layer of security for login',
          'explanation': '2FA requires two different authentication factors to verify identity.',
        },
        {
          'question': 'What is a firewall?',
          'options': ['A network security system that monitors traffic', 'A building protection', 'A computer case', 'A browser extension'],
          'correctAnswer': 'A network security system that monitors traffic',
          'explanation': 'A firewall monitors and controls incoming and outgoing network traffic.',
        },
        {
          'question': 'What is encryption?',
          'options': ['Converting data into a coded format', 'Deleting data', 'Copying data', 'Compressing data'],
          'correctAnswer': 'Converting data into a coded format',
          'explanation': 'Encryption converts readable data into an encoded format to prevent unauthorized access.',
        },
        {
          'question': 'What is a VPN?',
          'options': ['Creates a secure encrypted connection over the internet', 'A virus', 'A programming language', 'An operating system'],
          'correctAnswer': 'Creates a secure encrypted connection over the internet',
          'explanation': 'A VPN extends a private network across a public network with encryption.',
        },
        {
          'question': 'What is social engineering?',
          'options': ['Manipulating people to reveal confidential information', 'Building social networks', 'A programming technique', 'A testing method'],
          'correctAnswer': 'Manipulating people to reveal confidential information',
          'explanation': 'Social engineering exploits human psychology to gain access to systems or data.',
        },
        {
          'question': 'What is ransomware?',
          'options': ['Malware that encrypts files and demands payment', 'A type of hardware', 'A security protocol', 'An encryption tool'],
          'correctAnswer': 'Malware that encrypts files and demands payment',
          'explanation': 'Ransomware locks users out of their files and demands payment for access.',
        },
        {
          'question': 'What is a DDoS attack?',
          'options': ['Overwhelms a server with traffic to make it unavailable', 'A data breach', 'A virus', 'A phishing attack'],
          'correctAnswer': 'Overwhelms a server with traffic to make it unavailable',
          'explanation': 'DDoS attacks flood a target with traffic from multiple sources to disrupt services.',
        },
      ],
    },
    'Mathematics': {
      'Beginner': [
        {
          'question': 'What is 7 × 8?',
          'options': ['56', '48', '64', '54'],
          'correctAnswer': '56',
          'explanation': '7 multiplied by 8 equals 56.',
        },
        {
          'question': 'What is the square root of 144?',
          'options': ['12', '14', '10', '16'],
          'correctAnswer': '12',
          'explanation': 'The square root of 144 is 12 because 12² = 144.',
        },
        {
          'question': 'What is the area of a rectangle with length 5 and width 3?',
          'options': ['15', '8', '16', '10'],
          'correctAnswer': '15',
          'explanation': 'Area = length × width = 5 × 3 = 15 square units.',
        },
        {
          'question': 'What is 15% of 200?',
          'options': ['30', '15', '20', '35'],
          'correctAnswer': '30',
          'explanation': '15% of 200 = 200 × 0.15 = 30.',
        },
        {
          'question': 'What is the next prime number after 7?',
          'options': ['11', '13', '9', '10'],
          'correctAnswer': '11',
          'explanation': 'After 7, the next prime number is 11 (not divisible by any other number).',
        },
        {
          'question': 'What is 2 raised to the power of 5?',
          'options': ['32', '25', '10', '64'],
          'correctAnswer': '32',
          'explanation': '2⁵ = 2 × 2 × 2 × 2 × 2 = 32.',
        },
        {
          'question': 'What is the perimeter of a square with side 6?',
          'options': ['24', '36', '12', '30'],
          'correctAnswer': '24',
          'explanation': 'Perimeter = 4 × side = 4 × 6 = 24 units.',
        },
        {
          'question': 'What is the value of π (pi) approximately?',
          'options': ['3.14', '2.14', '4.14', '3.41'],
          'correctAnswer': '3.14',
          'explanation': 'Pi (π) is approximately 3.14159, often rounded to 3.14.',
        },
        {
          'question': 'What is 12 × 12?',
          'options': ['144', '124', '132', '156'],
          'correctAnswer': '144',
          'explanation': '12 squared is 12 × 12 = 144.',
        },
        {
          'question': 'What is the sum of angles in a triangle?',
          'options': ['180 degrees', '360 degrees', '90 degrees', '270 degrees'],
          'correctAnswer': '180 degrees',
          'explanation': 'The interior angles of a triangle always sum to 180 degrees.',
        },
      ],
    },
    'General Knowledge': {
      'Beginner': [
        {
          'question': 'What is the capital of France?',
          'options': ['Paris', 'London', 'Berlin', 'Madrid'],
          'correctAnswer': 'Paris',
          'explanation': 'Paris is the capital and largest city of France.',
        },
        {
          'question': 'What is the largest planet in our solar system?',
          'options': ['Jupiter', 'Saturn', 'Earth', 'Neptune'],
          'correctAnswer': 'Jupiter',
          'explanation': 'Jupiter is the largest planet in our solar system.',
        },
        {
          'question': 'What is the chemical symbol for water?',
          'options': ['H2O', 'CO2', 'NaCl', 'O2'],
          'correctAnswer': 'H2O',
          'explanation': 'Water has the chemical formula H2O - two hydrogen atoms and one oxygen.',
        },
        {
          'question': 'Who wrote Romeo and Juliet?',
          'options': ['William Shakespeare', 'Charles Dickens', 'Jane Austen', 'Mark Twain'],
          'correctAnswer': 'William Shakespeare',
          'explanation': 'William Shakespeare wrote Romeo and Juliet in the late 16th century.',
        },
        {
          'question': 'What is the speed of light approximately?',
          'options': ['300,000 km/s', '150,000 km/s', '500,000 km/s', '100,000 km/s'],
          'correctAnswer': '300,000 km/s',
          'explanation': 'The speed of light in vacuum is approximately 300,000 kilometers per second.',
        },
        {
          'question': 'Which country has the largest population?',
          'options': ['India', 'China', 'USA', 'Indonesia'],
          'correctAnswer': 'India',
          'explanation': 'India is currently the most populous country in the world.',
        },
        {
          'question': 'What is the tallest mountain in the world?',
          'options': ['Mount Everest', 'K2', 'Kangchenjunga', 'Lhotse'],
          'correctAnswer': 'Mount Everest',
          'explanation': 'Mount Everest is the highest mountain above sea level at 8,848 meters.',
        },
        {
          'question': 'What is the largest ocean?',
          'options': ['Pacific Ocean', 'Atlantic Ocean', 'Indian Ocean', 'Arctic Ocean'],
          'correctAnswer': 'Pacific Ocean',
          'explanation': 'The Pacific Ocean is the largest and deepest ocean on Earth.',
        },
        {
          'question': 'Which element has the atomic number 1?',
          'options': ['Hydrogen', 'Helium', 'Lithium', 'Carbon'],
          'correctAnswer': 'Hydrogen',
          'explanation': 'Hydrogen is the first element on the periodic table with atomic number 1.',
        },
        {
          'question': 'What is the currency of Japan?',
          'options': ['Japanese Yen', 'Chinese Yuan', 'Korean Won', 'Indian Rupee'],
          'correctAnswer': 'Japanese Yen',
          'explanation': 'The Japanese Yen is the official currency of Japan.',
        },
        {
          'question': 'Who painted the Mona Lisa?',
          'options': ['Leonardo da Vinci', 'Michelangelo', 'Raphael', 'Vincent van Gogh'],
          'correctAnswer': 'Leonardo da Vinci',
          'explanation': 'Leonardo da Vinci painted the Mona Lisa in the early 16th century.',
        },
        {
          'question': 'What is the largest mammal?',
          'options': ['Blue whale', 'Elephant', 'Giraffe', 'Hippopotamus'],
          'correctAnswer': 'Blue whale',
          'explanation': 'The blue whale is the largest animal ever known to have existed.',
        },
        {
          'question': 'What year did World War II end?',
          'options': ['1945', '1944', '1946', '1943'],
          'correctAnswer': '1945',
          'explanation': 'World War II ended in 1945 with the surrender of Axis powers.',
        },
        {
          'question': 'What is the smallest country in the world?',
          'options': ['Vatican City', 'Monaco', 'San Marino', 'Liechtenstein'],
          'correctAnswer': 'Vatican City',
          'explanation': 'Vatican City is the smallest independent state by area and population.',
        },
        {
          'question': 'Which gas do plants absorb from the atmosphere?',
          'options': ['Carbon dioxide', 'Oxygen', 'Nitrogen', 'Hydrogen'],
          'correctAnswer': 'Carbon dioxide',
          'explanation': 'Plants absorb carbon dioxide during photosynthesis to produce glucose.',
        },
      ],
    },
  };

  static List<QuestionModel> getQuestions({
    required String category,
    required String difficulty,
    required int count,
    String? customTopic,
  }) {
    String categoryKey = customTopic ?? category;
    List<Map<String, dynamic>> pool = [];

    if (_questions.containsKey(categoryKey)) {
      final categoryQuestions = _questions[categoryKey]!;
      final difficultyKey = _getDifficultyKey(difficulty);

      pool.addAll(categoryQuestions[difficultyKey] ?? []);
      for (final d in _orderedDifficulties) {
        if (pool.length >= count) break;
        if (d != difficultyKey && categoryQuestions.containsKey(d)) {
          pool.addAll(categoryQuestions[d]!);
        }
      }
    } else {
      for (final cat in _questions.values) {
        for (final qs in cat.values) {
          pool.addAll(qs);
        }
      }
    }

    if (pool.isEmpty) {
      pool = _fallbackQuestions;
    }

    pool.shuffle(_random);
    final selected = pool.take(count).toList();
    if (selected.length < count) {
      while (selected.length < count) {
        selected.add(pool[_random.nextInt(pool.length)]);
      }
    }

    return selected.asMap().entries.map((e) {
      final q = e.value;
      final options = List<String>.from(q['options'] as List);
      options.shuffle(_random);
      return QuestionModel(
        id: 'q${e.key + 1}',
        question: q['question'] as String,
        options: options,
        correctAnswer: q['correctAnswer'] as String,
        explanation: q['explanation'] as String? ?? '',
      );
    }).toList();
  }

  static String _getDifficultyKey(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return 'Beginner';
      case 'intermediate':
        return 'Intermediate';
      case 'advanced':
        return 'Advanced';
      case 'expert':
        return 'Advanced';
      default:
        return 'Beginner';
    }
  }

  static const List<String> _orderedDifficulties = [
    'Advanced', 'Intermediate', 'Beginner',
  ];

  static const List<Map<String, dynamic>> _fallbackQuestions = [
    {
      'question': 'What does CPU stand for?',
      'options': ['Central Processing Unit', 'Computer Personal Unit', 'Central Process Unit', 'Computer Processing Unit'],
      'correctAnswer': 'Central Processing Unit',
      'explanation': 'CPU stands for Central Processing Unit, the brain of the computer.',
    },
    {
      'question': 'What is the full form of HTML?',
      'options': ['HyperText Markup Language', 'High Tech Modern Language', 'HyperText Modern Language', 'Hyper Transfer Markup Language'],
      'correctAnswer': 'HyperText Markup Language',
      'explanation': 'HTML stands for HyperText Markup Language, used for creating web pages.',
    },
    {
      'question': 'What does RAM stand for?',
      'options': ['Random Access Memory', 'Read Access Memory', 'Run Access Memory', 'Random Algorithm Memory'],
      'correctAnswer': 'Random Access Memory',
      'explanation': 'RAM is a type of computer memory that can be read and changed.',
    },
    {
      'question': 'What is the binary representation of 5?',
      'options': ['101', '110', '100', '111'],
      'correctAnswer': '101',
      'explanation': '5 in binary is 101 (1×4 + 0×2 + 1×1 = 5).',
    },
    {
      'question': 'What does API stand for?',
      'options': ['Application Programming Interface', 'Application Process Integration', 'Automated Program Interface', 'Application Program Interaction'],
      'correctAnswer': 'Application Programming Interface',
      'explanation': 'API defines how software components should interact with each other.',
    },
  ];
}
