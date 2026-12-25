      *>--- conformance-case
      *> id: type_declaration_argument_fixed_length
      *> rules: [AR-15.3-p4, 2014-AR-15.3-p4, AR-15.3-14,
      *>    2014-AR-15.3-13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3 p4: "If any function permits a type declaration as
      *> an argument, the type declaration shall not describe a
      *> variable-length group." The legal side: LENGTH permits a
      *> type-name (§2014:15.46.2 AR1), and these type declarations
      *> describe an elementary item and a group whose items all have a
      *> fixed length.
      *>
      *> T-ELEM is 7 alphanumeric characters. T-GRP is 3 + 2 x 5 = 13.
      *> No item is declared with either type: the function reads the
      *> declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-ELEM TYPEDEF PIC X(7).
       01  T-GRP TYPEDEF.
           05  TA PIC X(3).
           05  TB PIC X(5) OCCURS 2 TIMES.
       01  L PIC 9(4).
       01  L-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE L = FUNCTION LENGTH (T-ELEM).
           MOVE L TO L-E.
           DISPLAY "ELEMENTARY " L-E.
           COMPUTE L = FUNCTION LENGTH (T-GRP).
           MOVE L TO L-E.
           DISPLAY "GROUP " L-E.
           STOP RUN.
