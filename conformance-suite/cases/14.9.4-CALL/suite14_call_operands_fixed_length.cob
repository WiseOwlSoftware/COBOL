      *>--- conformance-case
      *> id: suite14_call_operands_fixed_length
      *> rules: [SR-14.9.4.3-11, 2014-SR-14.9.4.2-11, SR-14.9.4.3-12,
      *>    2014-SR-14.9.4.2-12]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2, formats 1 and 2, SR11: "Identifier-2 and
      *> identifier-3 shall not be described with the ANY LENGTH
      *> clause." SR12: "Identifier-2 shall not reference a
      *> variable-length group."
      *> The legal side. S14CALFB is called with a formal parameter P
      *> that has the ANY LENGTH clause; it passes the content on by
      *> moving it to W, an item of its own of fixed length, and names
      *> W, not P, in its format 1 CALL statement. The returning item C
      *> is fixed too. The second argument is a group with an
      *> occurs-depending table. Such a group is a fixed-length group:
      *> a variable-length group "has at least one dynamic-length
      *> elementary item or dynamic-capacity table as a subordinate
      *> item" (§2014:8.5.1.9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CALFA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A5 PIC X(5) VALUE "HELLO".
       01  A3 PIC X(3) VALUE "BYE".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14CALFB" AS NESTED USING BY REFERENCE A5
           CALL "S14CALFB" AS NESTED USING BY REFERENCE A3
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CALFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(6).
       01  C PIC X(3).
       01  G.
           05  N PIC 9 VALUE 2.
           05  T PIC X VALUE "T" OCCURS 1 TO 3 TIMES
               DEPENDING ON N.
       LINKAGE SECTION.
       01  P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE P.
       MAIN-P.
           MOVE P TO W
           CALL "S14CALFC" USING BY REFERENCE W BY CONTENT G
               RETURNING C
           DISPLAY "W [" W "] C [" C "]"
           EXIT PROGRAM.
       END PROGRAM S14CALFB.
       END PROGRAM S14CALFA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CALFC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LW PIC X(6).
       01  LG.
           05  LN PIC 9.
           05  LT PIC X OCCURS 1 TO 3 TIMES DEPENDING ON LN.
       01  LC PIC X(3).
       PROCEDURE DIVISION USING LW LG RETURNING LC.
       MAIN-P.
           DISPLAY "LW [" LW "] LT [" LT (1) LT (2) "]"
           MOVE "*" TO LW (1:1)
           MOVE LW (2:3) TO LC
           EXIT PROGRAM.
       END PROGRAM S14CALFC.
