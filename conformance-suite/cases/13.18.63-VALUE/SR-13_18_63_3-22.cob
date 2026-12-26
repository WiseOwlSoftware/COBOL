      *>--- conformance-case
      *> id: SR-13_18_63_3-22
      *> rules: [SR-13.18.63.3-22, 2014-GR-13.18.63.3-14,
      *>    GR-8.5.1.9.1-p3, 2014-GR-8.5.1.6.3-p3, GR-13.18.63.4-14,
      *>    2014-SR-13.18.63.2-19]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR22 lets a VALUE clause without the TO
      *> phrase stand under OCCURS DYNAMIC when that has a TO phrase,
      *> as here. §2023:13.18.63.4 GR14 (§2014:13.18.63.3 GR14): it is
      *> "as if the TO phrase were specified with", for a
      *> dynamic-capacity table, "the expected number of occurrences",
      *> which is the 5 of the OCCURS clause.
      *> §2023:13.18.63.4 GR16b (§2014:13.18.63.3 GR16b): "If no TO
      *> phrase is specified in the VALUE clause, the initial capacity
      *> is set equal to the expected capacity specified in the OCCURS
      *> clause." So the capacity is 5, not the 2 of the FROM phrase,
      *> and the elements are X, Y, X, Y, X.
      *> Fails if the capacity is another one or the literals are not
      *> repeated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TAB.
           05  WS-EL OCCURS DYNAMIC CAPACITY IN WS-CAP
                     FROM 2 TO 5 INITIALIZED.
               10  WS-CH PIC X VALUES ARE "X" "Y" FROM (1).
       01  N PIC Z.
       PROCEDURE DIVISION.
           MOVE WS-CAP TO N
           DISPLAY N
           DISPLAY WS-CH (1) WS-CH (2) WS-CH (3)
           STOP RUN.
