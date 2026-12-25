      *>--- conformance-case
      *> id: suite14_group_usage_of_the_items
      *> rules: [GR-13.18.60.4-1, 2014-GR-13.18.60.3-1,
      *>    2002-GR-13.16.58.3-1, SR-13.18.60.3-13,
      *>    2014-SR-13.18.60.2-13, 2002-SR-13.16.58.2-12]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.3 GR1: "If the USAGE clause is specified or
      *> implied at a group level, it applies only to each elementary
      *> item in the group. Unless the GROUP-USAGE clause is also
      *> specified or implied, the USAGE clause applies only to each
      *> elementary item in the group and not to the group itself."
      *> It applies to each elementary item: A and B of G, at two
      *> levels, have the size of C, which has the same picture and
      *> USAGE BINARY itself. What size that is, the implementor says,
      *> and it is not shown. Each holds a value of seven digits
      *> ("Sufficient computer storage shall be allocated by the
      *> implementor to contain the maximum range of values implied by
      *> the associated decimal picture character-string", GR4).
      *> It does not apply to the group: H is an alphanumeric group
      *> item, so it takes asterisks in a MOVE, is compared with them
      *> and can be the operand of INSPECT, none of which an item of
      *> usage binary can. No item of H is referenced afterwards.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GUSIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE IS BINARY.
           05  A PIC S9(7).
           05  G5.
               10  B PIC S9(7).
       01  C PIC S9(7) USAGE IS BINARY.
       01  H USAGE IS BINARY.
           05  H1 PIC S9(7).
           05  H2 PIC S9(7).
       01  E PIC -(7)9.
       01  N PIC 9(3) VALUE 0.
       01  L PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BYTE-LENGTH(A) = FUNCTION BYTE-LENGTH(C)
               AND FUNCTION BYTE-LENGTH(B) = FUNCTION BYTE-LENGTH(C)
               DISPLAY "ITEMS HAVE THE USAGE"
           ELSE
               DISPLAY "ITEMS ?"
           END-IF
           MOVE -1234567 TO A
           ADD 7 TO A GIVING B
           MOVE A TO E
           DISPLAY E
           MOVE B TO E
           DISPLAY E
           MOVE ALL "*" TO H
           IF H = ALL "*"
               DISPLAY "GROUP IS ALPHANUMERIC"
           ELSE
               DISPLAY "GROUP ?"
           END-IF
           INSPECT H TALLYING N FOR ALL "*"
           COMPUTE L = FUNCTION LENGTH(H)
           IF N = L
               DISPLAY "ALL ASTERISKS"
           ELSE
               DISPLAY "COUNT ?"
           END-IF
           STOP RUN.
