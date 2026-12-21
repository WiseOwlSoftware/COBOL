      *>--- conformance-case
      *> id: pb7522-same-as-varying-subscript-2002
      *> rules: [2002-SR-13.16.47.2-1, 2002-GR-13.16.47.3-1,
      *>     2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7522 - at COBOL-2002 the SAME AS data-name-1 may be a
      *> table element written with a data-name or an arithmetic
      *> expression as its subscript. data-name-1 is a user-defined word
      *> "including qualification and subscription if needed" and the
      *> clause's rule says only "Data-name-1 may be qualified."; a table
      *> element reference shall be subscripted.
      *>   cite.py: OK  §2002:5.1.3, §2002:13.16.47.2 SR1
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> "The effect of the SAME AS clause is as though the data
      *> description identified by data-name-1 had been coded in place
      *> of the SAME AS clause" (§2002:13.16.47.3 GR1), and every
      *> occurrence of X has the one description, PIC 9(3).
      *>
      *> Derived. Y and Z are each PIC 9(3): MOVE 12345 TO Y keeps the
      *> low-order three digits, 345; MOVE 7 TO Z gives 007. Each is
      *> moved to a PIC X(5) item, left-justified and space-filled
      *> (§2002:14.5.8 GR5): 345  /007. A description other than
      *> X's would keep other digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522SA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES.
               10  X PIC 9(3).
               10  W PIC X(2).
       01  I PIC 9 VALUE 2.
       01  Y SAME AS X (I).
       01  Z SAME AS X (I + 1).
       01  DY PIC X(5).
       01  DZ PIC X(5).
       PROCEDURE DIVISION.
           MOVE 12345 TO Y
           MOVE 7 TO Z
           MOVE Y TO DY
           MOVE Z TO DZ
           DISPLAY DY "/" DZ
           STOP RUN.
