      *>--- conformance-case
      *> id: sign_clause_every_subject
      *> rules: [2002-SR-13.16.50.2-1, 2002-GR-13.16.50.3-5,
      *>    2014-SR-13.18.52.2-1, SR-13.18.52.3-1, GR-13.18.52.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.50.2 SR1: the entries that may have a SIGN
      *> clause: a numeric item with S, an alphanumeric group, a
      *> national group, a strongly-typed group; the report item is
      *> in another test. GR5a: without SEPARATE the sign is
      *> associated with the leading or the trailing digit, so it
      *> takes no position: the length is 3 in both forms and the
      *> value, -12, is kept and computed with. What the signed
      *> digit looks like is the implementor's (GR5b), so nothing
      *> shows it.
      *> The groups have SEPARATE, which their one item takes
      *> (GR1), and the group's own characters show it: -012
      *> leading, 012- trailing, the second in national characters;
      *> the item of the strongly-typed group is four characters
      *> long.
      *> Fails if a subject is refused, if the sign without
      *> SEPARATE takes a position or is lost, or if a group's
      *> clause does not reach its item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SL PIC S9(3) SIGN IS LEADING.
       01  ST PIC S9(3) SIGN IS TRAILING.
       01  G-X SIGN IS LEADING SEPARATE CHARACTER.
           05  G-X1 PIC S9(3).
       01  G-N GROUP-USAGE NATIONAL SIGN TRAILING SEPARATE.
           05  G-N1 PIC S9(3).
       01  T-S TYPEDEF STRONG SIGN IS LEADING SEPARATE.
           05  T-S1 PIC S9(3).
       01  V-S TYPE T-S.
       01  L PIC 9.
       01  L-X PIC X.
       01  E PIC +ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -12 TO SL ST G-X1 G-N1 T-S1 OF V-S
           MOVE FUNCTION LENGTH (SL) TO L
           MOVE L TO L-X
           DISPLAY "LEADING LENGTH " L-X
           MOVE FUNCTION LENGTH (ST) TO L
           MOVE L TO L-X
           DISPLAY "TRAILING LENGTH " L-X
           ADD 5 TO SL
           MOVE SL TO E
           DISPLAY "LEADING " E
           MOVE SL TO ST
           SUBTRACT 1 FROM ST
           MOVE ST TO E
           DISPLAY "TRAILING " E
           DISPLAY "GROUP " G-X
           IF G-N = N"012-"
               DISPLAY "NATIONAL GROUP 012-"
           ELSE
               DISPLAY "WRONG: NATIONAL GROUP 012-"
           END-IF
           MOVE FUNCTION LENGTH (T-S1 OF V-S) TO L
           MOVE L TO L-X
           DISPLAY "TYPED GROUP LENGTH " L-X
           MOVE T-S1 OF V-S TO E
           DISPLAY "TYPED GROUP " E
           STOP RUN.
