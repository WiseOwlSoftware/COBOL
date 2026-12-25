      *>--- conformance-case
      *> id: suite14_dynamic_table_value_to
      *> rules: [SR-13.18.63.3-22, 2014-SR-13.18.63.2-19,
      *>    GR-8.5.1.9.1-p3, 2014-GR-8.5.1.6.3-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR19: "A VALUE clause without the TO phrase
      *> shall not be specified in the same entry as an OCCURS clause
      *> with a DYNAMIC phrase but no TO phrase, or in any entry
      *> subordinate to such an OCCURS clause."
      *> The legal sides. T: VALUE without TO, the OCCURS clause has
      *> TO. "If no TO phrase is specified in the VALUE clause, the
      *> initial capacity is set equal to the expected capacity
      *> specified in the OCCURS clause" (§2014:13.18.63.3 GR16b), 3,
      *> and all three elements are initialized (GR13, GR14).
      *> U: the OCCURS clause has no TO, the VALUE clause in the same
      *> entry has it. W1: the same, in an entry subordinate to the
      *> table. Subscript-2 is the minimum capacity, 2, so the capacity
      *> stays 2 (GR16a).
      *> V: the OCCURS clause has no FROM phrase, so the minimum
      *> capacity is zero, and the capacity comes from the VALUE clause
      *> alone: it "may be initialized explicitly in the FROM phrase
      *> of the OCCURS clause or implicitly in the VALUE clause"
      *> (§2023:8.5.1.9.1 p3, §2014:8.5.1.6.3 p3). Subscript-2 is 3,
      *> within the expected capacity of 5, so the capacity is 3
      *> (GR16a). Fails if a VALUE clause only raises the value of a
      *> FROM phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DTVTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T OCCURS DYNAMIC CAPACITY IN CAP-T FROM 1 TO 3
               PIC X VALUE "A" FROM (1).
       01  G2.
           05  U OCCURS DYNAMIC CAPACITY IN CAP-U FROM 2
               PIC X VALUES ARE "B" "C" FROM (1) TO (2).
       01  G3.
           05  W OCCURS DYNAMIC CAPACITY IN CAP-W FROM 2.
               10  W1 PIC X(2) VALUE "DE" FROM (1) TO (2).
       01  G4.
           05  V OCCURS DYNAMIC CAPACITY IN CAP-V TO 5
               PIC X VALUE "F" FROM (1) TO (3).
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CAP-T TO E
           DISPLAY "T" E " " T (1) T (2) T (3)
           MOVE CAP-U TO E
           DISPLAY "U" E " " U (1) U (2)
           MOVE CAP-W TO E
           DISPLAY "W" E " " W1 (1) W1 (2)
           MOVE CAP-V TO E
           DISPLAY "V" E " " V (1) V (2) V (3)
           STOP RUN.
