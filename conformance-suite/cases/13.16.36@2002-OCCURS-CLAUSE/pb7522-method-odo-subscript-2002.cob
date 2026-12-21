      *>--- conformance-case
      *> id: pb7522-method-odo-subscript-2002
      *> rules: [2002-SR-13.16.36.2-2, 2002-GR-13.16.36.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - a method's LOCAL-STORAGE tables whose
      *> OCCURS DEPENDING ON objects are subscripted by a division,
      *> CNT (N / 2), and by a function, CNU (FUNCTION MOD (M, 3)).
      *> A subscript is an arithmetic expression (§2002:8.4.1.2.1), and
      *> data-name-1 is read at each reference to the table
      *> (§2002:13.16.36.3 GR7), the subscript with it.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:13.16.36.3 GR7
      *>
      *> Derived. CNT (1) = 2, CNT (2) = 3, CNU (1) = 1, CNU (2) = 4.
      *> With N = 2 the count of E is CNT (1) = 2 and T is 2 + 2 = 4
      *> characters; with M = 4, MOD (4, 3) = 1, the count of EU is
      *> CNU (1) = 1 and U is 2 + 1 = 3: 000000004 000000003. With N = 4
      *> the count is CNT (2) = 3 and T is 5; with M = 5, MOD (5, 3) = 2,
      *> the count is CNU (2) = 4 and U is 6: 000000005 000000006.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522OM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7522MC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB7522MC "RUNIT".
           STOP RUN.
       END PROGRAM PB7522OM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7522MC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 T.
          05 CNT PIC 9 OCCURS 2.
          05 E PIC X OCCURS 1 TO 4 DEPENDING ON CNT (N / 2).
       01 M PIC 9 VALUE 4.
       01 U.
          05 CNU PIC 9 OCCURS 2.
          05 EU PIC X OCCURS 1 TO 4
                DEPENDING ON CNU (FUNCTION MOD (M, 3)).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 2 TO CNT (1) MOVE 3 TO CNT (2)
           MOVE 1 TO CNU (1) MOVE 4 TO CNU (2)
           DISPLAY FUNCTION LENGTH (T) " " FUNCTION LENGTH (U)
           MOVE 4 TO N MOVE 5 TO M
           DISPLAY FUNCTION LENGTH (T) " " FUNCTION LENGTH (U).
       END METHOD RUNIT.
       END FACTORY.
       END CLASS PB7522MC.
