      *>--- conformance-case
      *> id: suite14_typedef_of_typedefs
      *> rules: [SR-13.18.58.3-2, 2014-SR-13.18.58.2-2,
      *>    GR-13.18.58.4-2, 2014-GR-13.18.58.3-2,
      *>    2002-GR-13.16.56.3-2, GR-13.18.58.4-1,
      *>    2014-GR-13.18.58.3-1, 2002-GR-13.16.56.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.58.2 SR2: "The description of the subject of the
      *> entry, including its subordinate items, shall not contain a
      *> TYPE clause that directly or indirectly references this type
      *> definition." The legal side: T-WHOLE holds two TYPE clauses,
      *> of T-PART, which refers to no type.
      *> §2014:13.18.58.3 GR2: "A type declaration has no storage
      *> associated with it." So the data are only in V1 and V2, items
      *> of the type with storage of their own: a change of V2 leaves
      *> V1 as it was. The item PZ of T-IDLE, a type that no entry
      *> uses, is no data item: "any reference to a name that is the
      *> same as a data-name in the subordinate entry is a reference to
      *> another resource, if there is another resource with that name"
      *> (GR1), here the PZ of level 77.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14TDOTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-PART TYPEDEF.
           05  PA PIC X(2).
           05  PB PIC X.
       01  T-WHOLE TYPEDEF.
           05  W1 TYPE T-PART.
           05  W2 TYPE T-PART.
       01  T-IDLE TYPEDEF.
           05  PZ PIC X(3) VALUE "TYP".
       01  V1 TYPE T-WHOLE.
       01  V2 TYPE T-WHOLE.
       77  PZ PIC X(5) VALUE "OTHER".
       01  X8 PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO PA OF W1 OF V1
           MOVE "C" TO PB OF W1 OF V1
           MOVE "DE" TO PA OF W2 OF V1
           MOVE "F" TO PB OF W2 OF V1
           MOVE V1 TO V2
           MOVE "ZZ" TO PA OF W2 OF V2
           MOVE V1 TO X8
           DISPLAY "V1 [" X8 "]"
           MOVE V2 TO X8
           DISPLAY "V2 [" X8 "]"
           DISPLAY "PZ [" PZ "]"
           STOP RUN.
