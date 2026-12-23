      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-records
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, which records are held as characters.
      *>   Each record holds xyz, the table abc and uvw. Occurrence 4
      *>   of the 3 is read, and "#" is stored there.
      *> Held as characters, the read gives the neighbour's u and
      *>   the store changes it: a REDEFINES of the record, by either
      *>   name, or of a group that holds the table; a file with two
      *>   record descriptions; a file that shares a SAME RECORD
      *>   AREA; an EXTERNAL record and the record of an EXTERNAL
      *>   file; a BASED record; a record with an item in ADDRESS OF;
      *>   a record with an item that CALL passes BY REFERENCE; a
      *>   formal parameter.
      *> Not held as characters, the read gives nothing and the
      *>   store is lost: a record with none of these; local-storage;
      *>   a file with one record description; a REDEFINES of another
      *>   part of the record; a GLOBAL record; a record that CALL
      *>   passes BY CONTENT or names in RETURNING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63SR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d14a63s1.dat".
           SELECT F2 ASSIGN TO "d14a63s2.dat".
           SELECT F3 ASSIGN TO "d14a63s3.dat".
           SELECT F4 ASSIGN TO "d14a63s4.dat".
           SELECT F5 ASSIGN TO "d14a63s5.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F3 F4.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 G-ONE-DESCRIPTION.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       FD F2.
       01 G-TWO-DESCRIPTIONS.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 F2-B PIC X(9).
       FD F3.
       01 G-SAME-RECORD-AREA.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       FD F4.
       01 F4-R PIC X(9).
       FD F5 IS EXTERNAL.
       01 G-EXTERNAL-FILE.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 4.
       01 P USAGE POINTER.
       01 X9 PIC X(9).
       01 G-PLAIN.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-REDEFINED.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-REDEFINING REDEFINES G-REDEFINED.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-GROUP-REDEFINED.
          02 GG.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
          02 GR REDEFINES GG PIC X(9).
       01 G-OTHER-REDEFINED.
          05 Q PIC XX.
          05 QR REDEFINES Q PIC 99.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-EXTERNAL IS EXTERNAL.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-GLOBAL IS GLOBAL.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-BASED BASED.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-ADDRESS-OF.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-REFERENCE.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-CONTENT.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       01 G-RETURNING.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       LOCAL-STORAGE SECTION.
       01 G-LOCAL.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3 F5.
           ALLOCATE G-BASED.
           SET P TO ADDRESS OF BEF OF G-ADDRESS-OF.
           CALL "D14A63SX" USING AFT OF G-REFERENCE.
           CALL "D14A63SX" USING BY CONTENT G-CONTENT.
           CALL "D14A63SY" RETURNING G-RETURNING.
           MOVE "xyzabcuvw" TO G-REDEFINED.
           DISPLAY "REDEFINED          ["
               E OF G-REDEFINED (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-REDEFINED (I).
           DISPLAY G-REDEFINED.
           MOVE "xyzabcuvw" TO G-REDEFINING.
           DISPLAY "REDEFINING         ["
               E OF G-REDEFINING (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-REDEFINING (I).
           DISPLAY G-REDEFINING.
           MOVE "xyzabcuvw" TO G-TWO-DESCRIPTIONS.
           DISPLAY "TWO-DESCRIPTIONS   ["
               E OF G-TWO-DESCRIPTIONS (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-TWO-DESCRIPTIONS (I).
           DISPLAY G-TWO-DESCRIPTIONS.
           MOVE "xyzabcuvw" TO G-SAME-RECORD-AREA.
           DISPLAY "SAME-RECORD-AREA   ["
               E OF G-SAME-RECORD-AREA (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-SAME-RECORD-AREA (I).
           DISPLAY G-SAME-RECORD-AREA.
           MOVE "xyzabcuvw" TO G-EXTERNAL.
           DISPLAY "EXTERNAL           ["
               E OF G-EXTERNAL (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-EXTERNAL (I).
           DISPLAY G-EXTERNAL.
           MOVE "xyzabcuvw" TO G-EXTERNAL-FILE.
           DISPLAY "EXTERNAL-FILE      ["
               E OF G-EXTERNAL-FILE (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-EXTERNAL-FILE (I).
           DISPLAY G-EXTERNAL-FILE.
           MOVE "xyzabcuvw" TO G-BASED.
           DISPLAY "BASED              ["
               E OF G-BASED (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-BASED (I).
           DISPLAY G-BASED.
           MOVE "xyzabcuvw" TO G-ADDRESS-OF.
           DISPLAY "ADDRESS-OF         ["
               E OF G-ADDRESS-OF (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-ADDRESS-OF (I).
           DISPLAY G-ADDRESS-OF.
           MOVE "xyzabcuvw" TO G-REFERENCE.
           DISPLAY "REFERENCE          ["
               E OF G-REFERENCE (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-REFERENCE (I).
           DISPLAY G-REFERENCE.
           MOVE "xyzabcuvw" TO G-PLAIN.
           DISPLAY "PLAIN              ["
               E OF G-PLAIN (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-PLAIN (I).
           DISPLAY G-PLAIN.
           MOVE "xyzabcuvw" TO G-LOCAL.
           DISPLAY "LOCAL              ["
               E OF G-LOCAL (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-LOCAL (I).
           DISPLAY G-LOCAL.
           MOVE "xyzabcuvw" TO G-ONE-DESCRIPTION.
           DISPLAY "ONE-DESCRIPTION    ["
               E OF G-ONE-DESCRIPTION (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-ONE-DESCRIPTION (I).
           DISPLAY G-ONE-DESCRIPTION.
           MOVE "12xyzabcuvw" TO G-OTHER-REDEFINED.
           DISPLAY "OTHER-REDEFINED    ["
               E OF G-OTHER-REDEFINED (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-OTHER-REDEFINED (I).
           DISPLAY G-OTHER-REDEFINED.
           MOVE "xyzabcuvw" TO G-GLOBAL.
           DISPLAY "GLOBAL             ["
               E OF G-GLOBAL (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-GLOBAL (I).
           DISPLAY G-GLOBAL.
           MOVE "xyzabcuvw" TO G-CONTENT.
           DISPLAY "CONTENT            ["
               E OF G-CONTENT (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-CONTENT (I).
           DISPLAY G-CONTENT.
           MOVE "xyzabcuvw" TO G-RETURNING.
           DISPLAY "RETURNING          ["
               E OF G-RETURNING (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-RETURNING (I).
           DISPLAY G-RETURNING.
           MOVE "xyzabcuvw" TO GG.
           DISPLAY "GROUP-REDEFINED    ["
               E OF G-GROUP-REDEFINED (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-GROUP-REDEFINED (I).
           DISPLAY G-GROUP-REDEFINED.
           CALL "D14A63SF" USING X9.
           CLOSE F1 F2 F3 F5.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63SF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 4.
       LINKAGE SECTION.
       01 G-FORMAL.
          05 BEF PIC X(3).
          05 E PIC X OCCURS 3 TIMES.
          05 AFT PIC X(3).
       PROCEDURE DIVISION USING G-FORMAL.
       MAIN-P.
           MOVE "xyzabcuvw" TO G-FORMAL.
           DISPLAY "FORMAL             ["
               E OF G-FORMAL (I) "] " WITH NO ADVANCING.
           MOVE "#" TO E OF G-FORMAL (I).
           DISPLAY G-FORMAL.
           GOBACK.
       END PROGRAM D14A63SF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63SX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       PROCEDURE DIVISION USING A.
       MAIN-P.
           GOBACK.
       END PROGRAM D14A63SX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63SY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(9).
       PROCEDURE DIVISION RETURNING A.
       MAIN-P.
           MOVE SPACES TO A.
           GOBACK.
       END PROGRAM D14A63SY.
       END PROGRAM D14A63SR.
