      *>--- conformance-case
      *> id: relation-noninteger-literal-as-the-object-85
      *> rules: [1985-SR-VI.6.3.1.1.2-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: relation-noninteger-as-the-object-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2 rule 3: "A noninteger numeric operand cannot
      *> be compared to a nonnumeric operand." The object is a numeric
      *> literal with a decimal place and the subject X is alphanumeric.
      *> Fails if only data items, or only the subject, are examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNIOBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 1.5.
       01  I PIC 99 VALUE 15.
       01  X PIC XX VALUE "15".
       PROCEDURE DIVISION.
       P1.
<<         IF X = 1.5 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
