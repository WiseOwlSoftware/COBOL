- **D-PROGRAM-MEMBERS — The size of one program, function or class (§2023:4.5, §1985:I.1.7 — the limits of an implementation)**:
  ⚠ implementor-defined. A program, a function, the object part of a class and its factory part are each compiled into one
  .NET class, and the .NET runtime loads a class of at most **65,521 methods, 65,535 instance fields and 65,535 static
  fields**. The length of a procedure division does not count, nor do the arguments of a CALL statement. What counts:
  a data item of level 1 or 77 is one field, and the description of each numeric item, subordinate items included, is one
  static field; each reference to a user-defined function takes up to two methods, one field for the result and, when the result
  is numeric, one static field; a computed value a statement holds takes a field and, when it is numeric, a static field.
  So one program can have about 65,000 numeric items, or about 32,000 references to user-defined functions. A contained
  program is a class of its own and has these numbers for itself. Past a limit every back end refuses the compilation group
  with `COBOL9741`, at every edition, and names the program. The size of a data item has its own limit, D-ITEM-SIZE, and so
  has the text of the literals, D-PROGRAM-TEXT.
