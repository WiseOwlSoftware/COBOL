      *>--- conformance-case
      *> id: suite14_length_in_national_positions
      *> rules: [RV-15.50.4-2, 2002-RV-15.39.3-2, 2014-RV-15.46.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.46.3 RV2: "If argument-1 is a national group item,
      *> an elementary data item of usage national other than a
      *> boolean data item, a national literal, or a type declaration
      *> for a data item of usage national, the returned value is an
      *> integer equal to the length of argument-1 in national
      *> character positions."
      *> One line for each kind of argument the rule names. Each count
      *> would be larger if bytes were counted and a national
      *> character took more than one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LENNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-NAT TYPEDEF PIC N(6).
       01 G GROUP-USAGE NATIONAL.
          05 G-A PIC N(2).
          05 G-B PIC N(3).
       01 N4 PIC N(4).
       01 L PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (G) TO L
           DISPLAY "GROUP" L
           MOVE FUNCTION LENGTH (N4) TO L
           DISPLAY "ITEM" L
           MOVE FUNCTION LENGTH (N"ABC") TO L
           DISPLAY "LITERAL" L
           MOVE FUNCTION LENGTH (T-NAT) TO L
           DISPLAY "TYPE" L
           STOP RUN.
