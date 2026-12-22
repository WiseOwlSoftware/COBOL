      *>--- conformance-case
      *> id: pb7790_value_all_one_character_edited
      *> rules: [2002-SR-8.3.1.2.5.2-3, 2014-SR-8.3.1.2.5.2-3,
      *>     SR-8.3.3.6.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.5.2 SR3, §2014:8.3.1.2.5.2 SR3 and
      *> §2023:8.3.3.6.3 SR3: "If the length of literal-1 is greater
      *> than one, it is not permitted to be associated with a numeric
      *> or numeric-edited item."
      *> The control of the pb7790-value-all-multichar tests: the
      *> literal-1 of each ALL literal over a numeric-edited item is one
      *> character long, which the rule leaves alone, and the longer ones
      *> are associated with an alphanumeric group and an alphanumeric
      *> item. §2002:8.3.1.2.5.3 GR2b: "the string of characters is
      *> repeated character by character until the size of the resultant
      *> string is greater than or equal to the number of character
      *> positions in the associated data item". SET C TO TRUE and TO
      *> FALSE place the literals of the condition-name's VALUE clause.
      *> A compiler that refused every ALL literal over an edited item,
      *> or one that asked the rule of the group, fails here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7790C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC ZZ99 VALUE ALL "1".
           88 C VALUE ALL "2" WHEN SET TO FALSE IS ALL "3".
       01  T.
           05 B PIC ZZ99 OCCURS 2
              VALUES ARE ALL "4" FROM (1) TO (2).
       01  G VALUE ALL "12".
           05 D PIC ZZ99.
       01  X PIC X(5) VALUE ALL "12".
       01  N PIC ZZ99 USAGE NATIONAL VALUE ALL N"5".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           SET C TO TRUE.
           DISPLAY A.
           SET C TO FALSE.
           DISPLAY A.
           DISPLAY T.
           DISPLAY D.
           DISPLAY X.
           IF N = N"5555" DISPLAY "NATIONAL 5555" ELSE
               DISPLAY "NATIONAL DIFFERS".
           STOP RUN.
