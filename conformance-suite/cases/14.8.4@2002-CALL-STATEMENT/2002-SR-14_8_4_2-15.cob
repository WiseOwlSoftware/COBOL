      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-15
      *> rules: [2002-SR-14.8.4.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR15: "Identifier-4 and any identifier
      *> specified in arithmetic-expression-1 or boolean-expression-1
      *> is a sending operand." The called program sees the values
      *> and stores new ones in its formal parameters; the
      *> identifiers, being sending operands only, keep their values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLSEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 N PIC 9(3) VALUE 40.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 N-E PIC ZZ9.
       01 B1-X PIC X(4).
       01 B2-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "CALLSNDS" AS NESTED
               USING BY CONTENT X N + 2 B1 B-AND B2
           MOVE N TO N-E
           MOVE B1 TO B1-X
           MOVE B2 TO B2-X
           DISPLAY "SENT " X " " N-E " " B1-X " " B2-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLSNDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E-N PIC ZZ9.
       01 E-B PIC X(4).
       LINKAGE SECTION.
       01 LX PIC X(4).
       01 LN PIC 9(3).
       01 LB PIC 1(4).
       PROCEDURE DIVISION USING LX LN LB.
       SUB-PARA.
           MOVE LN TO E-N
           MOVE LB TO E-B
           DISPLAY "GOT " LX " " E-N " " E-B
           MOVE "ZZZZ" TO LX
           MOVE 999 TO LN
           MOVE B"1111" TO LB
           EXIT PROGRAM.
       END PROGRAM CALLSNDS.
       END PROGRAM CALLSEND.
