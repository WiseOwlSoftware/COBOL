      *>--- conformance-case
      *> id: 2014-DOC-A_1-193
      *> rules: [2014-DOC-A.1-193]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.3 GR25: "Each implementor defines the precise effect
      *> of the USAGE FUNCTION-POINTER clause upon alignment, size, and
      *> representation of the data item". The determination (A.1 item 210 of
      *> 2023, shared by 2014-DOC-A.1-193): 8 character positions, no
      *> alignment; the positions hold X"00" eight times for NULL and an
      *> address token, never that, for an address.
      *>  FP      the length of the item itself is 8.
      *>  GROUP   3 + 8 + 2 = 13: an aligned pointer would need 5 more
      *>          positions after the 3.
      *>  NULL    the neighbours stand at positions 1-3 and 12-13, and the
      *>          eight positions between them are LOW-VALUES.
      *>  SET     the same neighbours, and the eight are not LOW-VALUES.
      *> The languages (COBOL only) are the NF-RAISED and B-NULL lines of
      *> pb452_function_address_runtime.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. D14A1193F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION D14A1193F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1193.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION D14A1193F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT TYPEDEF STRONG.
          05 A PIC X(3).
          05 P USAGE FUNCTION-POINTER TO D14A1193F.
          05 B PIC X(2).
       01 G TYPE GT.
       01 FP USAGE FUNCTION-POINTER TO D14A1193F.
       01 N PIC 99.
       01 W PIC X(13).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH(FP) TO N
           DISPLAY "FP    " N
           MOVE FUNCTION LENGTH(G) TO N
           DISPLAY "GROUP " N
           MOVE "abc" TO A OF G
           MOVE "zz" TO B OF G
           SET P OF G TO NULL
           DISPLAY "NULL"
           PERFORM SHOW-P
           SET P OF G TO ADDRESS OF FUNCTION D14A1193F
           IF P OF G = NULL DISPLAY "NULL" ELSE DISPLAY "SET" END-IF
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE G TO W
           IF W(4:8) = LOW-VALUES
               DISPLAY W(1:3) " LOW " W(12:2)
           ELSE
               DISPLAY W(1:3) " NOT LOW " W(12:2)
           END-IF.
       END PROGRAM D14A1193.
