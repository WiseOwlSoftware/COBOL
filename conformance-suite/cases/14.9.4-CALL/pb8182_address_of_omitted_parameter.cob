      *>--- conformance-case
      *> id: pb8182_address_of_omitted_parameter
      *> rules: [GR-14.9.4.4-12, 2014-GR-14.9.4.3-12, 2002-GR-14.8.4.3-12,
      *>    2014-GR-14.6.12.1.5-T14.72, 2002-GR-14.5.12.1.5-T14.61,
      *>    GR-14.6.13.1.6-T13.97]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> PB8182 - ADDRESS OF a parameter whose argument was omitted is a
      *> reference to that parameter: 14.9.4.4 GR12 (2014 14.9.4.3, 2002
      *> 14.8.4.3) excepts only a reference "as an argument or in the
      *> omitted-argument condition". The address-identifier "contains the
      *> address of identifier-1" (8.4.3.11.4 GR1), so each statement below
      *> that names G, N or T in one raises EC-PROGRAM-ARG-OMITTED, and
      *> RESUME abandons it. The second CALL gives every argument: nothing
      *> is raised.
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8182P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 B PIC 9(3) VALUE 5.
       01 C.
          05 C1 PIC X VALUE "X".
          05 C2 PIC X OCCURS 2 VALUE "Y".
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           CALL "PB8182S" AS NESTED USING OMITTED OMITTED OMITTED.
           DISPLAY "GIVEN".
           CALL "PB8182S" AS NESTED USING A B C.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8182S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 RS PIC X(3) BASED.
       LINKAGE SECTION.
       01 G PIC X(3).
       01 N PIC 9(3).
       01 T.
          05 T1 PIC X.
          05 T2 PIC X OCCURS 2.
       PROCEDURE DIVISION USING OPTIONAL G OPTIONAL N OPTIONAL T.
       DECLARATIVES.
       H0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       H0P.
           DISPLAY "   RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "ALPHANUMERIC".
           SET P TO ADDRESS OF G.
           DISPLAY "NUMERIC".
           SET P TO ADDRESS OF N.
           DISPLAY "GROUP".
           SET P TO ADDRESS OF T.
           DISPLAY "TABLE ELEMENT".
           SET P TO ADDRESS OF T2 (2).
           DISPLAY "REFERENCE MODIFIED".
           SET P TO ADDRESS OF G (2:1).
           DISPLAY "BASED ITEM".
           SET ADDRESS OF RS TO ADDRESS OF G.
           DISPLAY "RELATION".
           IF ADDRESS OF G = NULL DISPLAY "   NULL"
           ELSE DISPLAY "   NOT NULL" END-IF.
           DISPLAY "CONDITION".
           IF G IS OMITTED DISPLAY "   OMITTED"
           ELSE DISPLAY "   " RS END-IF.
           GOBACK.
       END PROGRAM PB8182S.
       END PROGRAM PB8182P.
