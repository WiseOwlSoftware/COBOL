      *>--- conformance-case
      *> id: l1m7-implicit-qualifier-ambiguous
      *> rules: [SR-8.4.2.2.1-5, SR-8.4.2.1-p1, 2014-SR-8.4.1.1-5,
      *>    2002-SR-8.4.1.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1m7-implicit-qualifier-ambiguous-control
      *> source-format: fixed
      *>---
      *> ISO §2023:8.4.2.2.1 SR5 + §2023:8.4.2.1 — an ODO object name that the
      *> implicit qualifiers leave NON-unique within the shared group.
      *> Rule 5: "... the names of any group items superordinate to
      *> both the data-name and the subject of the data description
      *> entry clause are used as implicit qualifiers for the
      *> reference, in addition to any explicit qualifiers needed to
      *> establish uniqueness within that group."
      *> cite.py: OK  §2023:8.4.2.2.1 SR5
      *> §2023:8.4.2.1: "In order to use a resource, a statement shall
      *> contain a reference that uniquely identifies that resource."
      *> cite.py: OK  §2023:8.4.2.1
      *> Both CNTs share only G with T, so the implicit qualifier G
      *> matches both; rule 5 still requires the explicit qualifier (A
      *> or B) that would establish uniqueness within G, and none is
      *> written.  No other exemption (rules 1-4, 6) applies.
      *> §2002:8.4.1.1 SR5 and §2014:8.4.1.1 SR5 say the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7IQX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A.
             10 CNT PIC 9.
          05 B.
             10 CNT PIC 9.
<<        05 T PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO CNT OF A
           MOVE 2 TO CNT OF B
           MOVE FUNCTION LENGTH (G) TO L
           IF L = 4
               DISPLAY "CNT OF B"
           ELSE
               DISPLAY "ANOTHER CNT"
           END-IF
           STOP RUN.
