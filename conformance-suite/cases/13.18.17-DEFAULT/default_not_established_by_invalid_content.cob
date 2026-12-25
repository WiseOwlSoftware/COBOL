      *>--- conformance-case
      *> id: default_not_established_by_invalid_content
      *> rules: [GR-13.18.17.4-1, 2002-GR-13.16.16.3-1,
      *>    2014-GR-13.18.17.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.17.4 GR1 (§2014:13.18.17.3 GR1, §2002:13.16.16.3
      *> GR1): an elementary item has a default value "if the item's
      *> associated internal indicator is set to invalid on format, or
      *> the item is implicitly or explicitly of usage display or
      *> national and contains all spaces". Invalid on content is not
      *> among the circumstances.
      *> Run 1: A is "A1B", valid on format and, by its CLASS clause,
      *> invalid on content. It has no default value, so OUT-A gets its
      *> actual content, and the INVALID clause of B, evaluated in the
      *> later stage four, does not find "DEF" in A: B is valid.
      *> Run 2: A is all spaces and has its default value: OUT-A gets
      *> "DEF", which is alphabetic, and B is invalid on relation.
      *> Run 3: A is "XYZ": no default value and nothing invalid.
      *> A compiler that establishes the default value for any invalid
      *> item prints R for B, or DEF for A, in run 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC X(3) DEFAULT "DEF" CLASS IS ALPHABETIC
                 DESTINATION IS OUT-A.
           05  B PIC X INVALID WHEN A = "DEF".
       01  OUT-A PIC X(3) VALUE SPACES.
       01  STATUS-ITEMS.
           05  ST-A PIC X
               VALIDATE-STATUS IS "C" WHEN ERROR ON CONTENT FOR A
               VALIDATE-STATUS IS "-" WHEN NO ERROR FOR A.
           05  ST-B PIC X
               VALIDATE-STATUS IS "R" WHEN ERROR ON RELATION FOR B
               VALIDATE-STATUS IS "-" WHEN NO ERROR FOR B.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A1BZ" TO REC
           VALIDATE REC
           DISPLAY "1 [" OUT-A "] " ST-A " " ST-B
           MOVE "   Z" TO REC
           VALIDATE REC
           DISPLAY "2 [" OUT-A "] " ST-A " " ST-B
           MOVE "XYZZ" TO REC
           VALIDATE REC
           DISPLAY "3 [" OUT-A "] " ST-A " " ST-B
           STOP RUN.
