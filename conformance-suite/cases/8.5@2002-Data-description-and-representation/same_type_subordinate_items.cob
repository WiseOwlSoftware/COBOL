      *>--- conformance-case
      *> id: same_type_subordinate_items
      *> rules: [2002-GR-8.5.3-p5, 2014-GR-8.5.3-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.3 and §2014:8.5.3: two typed items are of the same
      *> type also when they are described as subordinate items in
      *> equivalent type declarations, at the same relative position
      *> and with the same length.
      *> OUTER-G and INNER-G have different names, both start at the
      *> first position of NEST-T and both have 4 bytes. So the MOVE
      *> and the comparison, which ask for two items of the same type
      *> (§2002:14.8.24.2 SR2, §2002:8.8.4.1.1.2 SR1; §2014:14.9.24.2
      *> SR2, §2014:8.8.4.1.1.2 SR1), are legal.
      *> Fails if the items of a type must have the same name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEST-T TYPEDEF STRONG.
          05 OUTER-G.
             10 INNER-G.
                15 LEAF PIC X(4).
          05 TAIL PIC X(2).
       01 N1 TYPE NEST-T.
       01 N2 TYPE NEST-T.
       PROCEDURE DIVISION.
       M-P.
           MOVE "WXYZ" TO LEAF OF N1
           MOVE "12" TO TAIL OF N1
           MOVE "...." TO LEAF OF N2
           MOVE "--" TO TAIL OF N2
           MOVE OUTER-G OF N1 TO INNER-G OF N2
           DISPLAY LEAF OF N2 "/" TAIL OF N2
           IF OUTER-G OF N1 = INNER-G OF N2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           STOP RUN.
