      *>--- conformance-case
      *> id: SR-8_5_1_11_3-p1
      *> rules: [SR-8.5.1.11.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.11.3. Operations on dynamic-length items and
      *> dynamic table elements. An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 40.
       01 E PIC X DYNAMIC LENGTH LIMIT 40.
       01 NN PIC N DYNAMIC LENGTH LIMIT 40.
       01 X PIC X(8).
       01 Y PIC X(8).
       01 N PIC 9(3) VALUE 0.
       01 P PIC 9(3) VALUE 1.
       01 TB.
          05 TE PIC X(3) OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE "banana" TO D
           INSPECT D TALLYING N FOR ALL "an"
           IF N = 2 DISPLAY "1 OK" ELSE DISPLAY "1 BAD".
           INSPECT D REPLACING ALL "a" BY "o"
           DISPLAY "2[" D "]".
           INSPECT D CONVERTING "bn" TO "ld"
           DISPLAY "3[" D "]".
           MOVE "o" TO E MOVE 0 TO N
           INSPECT D TALLYING N FOR ALL E
           IF N = 3 DISPLAY "4 OK" ELSE DISPLAY "4 BAD".
           MOVE "ab" TO D MOVE SPACES TO X
           STRING D DELIMITED BY SIZE "z" DELIMITED BY SIZE INTO X
           DISPLAY "5[" X "]".
           MOVE "k=v" TO D MOVE "=" TO E
           MOVE SPACES TO X Y
           UNSTRING D DELIMITED BY E INTO X Y
           DISPLAY "6[" X "][" Y "]".
           MOVE "a,bcd" TO X
           UNSTRING X DELIMITED BY "," OR SPACE INTO D
              DELIMITER IN E COUNT IN N
           DISPLAY "7[" D "][" E "]".
           IF N = 1 DISPLAY "7N OK" ELSE DISPLAY "7N BAD".
           MOVE "yes" TO D
           EVALUATE D WHEN "no" DISPLAY "8 BAD"
              WHEN "yes" DISPLAY "8 OK" END-EVALUATE
           IF D IS ALPHABETIC DISPLAY "9 OK" ELSE DISPLAY "9 BAD".
           MOVE "aaabbbccc" TO TB MOVE "bbb" TO D SET IX TO 1
           SEARCH TE AT END DISPLAY "10 BAD"
              WHEN TE (IX) = D DISPLAY "10 OK" END-SEARCH
           INITIALIZE D
           IF FUNCTION LENGTH(D) = 0 DISPLAY "11 OK"
              ELSE DISPLAY "11 BAD".
           INITIALIZE D REPLACING ALPHANUMERIC DATA BY "xyz"
           DISPLAY "12[" D "]".
           DISPLAY "13[" FUNCTION UPPER-CASE(D) "]"
              "[" FUNCTION REVERSE(D) "]".
           DISPLAY "14[" D(2:1) "]".
           MOVE "Q" TO D(2:1)
           DISPLAY "15[" D "]".
           MOVE "12" TO D
           COMPUTE N = FUNCTION NUMVAL(D) + 1
           IF N = 13 DISPLAY "16 OK" ELSE DISPLAY "16 BAD".
           MOVE D TO N
           IF N = 12 DISPLAY "17 OK" ELSE DISPLAY "17 BAD".
           MOVE N"abc" TO NN
           IF NN = N"abc" DISPLAY "18 OK" ELSE DISPLAY "18 BAD".
           INSPECT NN REPLACING ALL N"b" BY N"x"
           IF NN = N"axc" DISPLAY "19 OK" ELSE DISPLAY "19 BAD".
           MOVE "DLB" TO D
           CALL D USING BY CONTENT D
           CALL "DLB" USING D
           DISPLAY "20[" D "]".
           CANCEL D
           STOP RUN.
       END PROGRAM DLA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X DYNAMIC LENGTH LIMIT 40.
       PROCEDURE DIVISION USING L.
           DISPLAY "L[" L "]"
           MOVE "longer text" TO L
           GOBACK.
       END PROGRAM DLB.
