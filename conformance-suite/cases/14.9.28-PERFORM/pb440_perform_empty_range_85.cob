      *>--- conformance-case
      *> id: pb440_perform_empty_range_85
      *> rules: [GR-14.9.28.4-4, GR-14.9.28.4-5, GR-14.9.28.4-8,
      *>    GR-14.9.28.4-9, GR-14.9.28.4-13, 1985-GR-II.6.5.1-2,
      *>    1985-GR-VI.6.21.4-3, 1985-GR-VI.6.21.4-4,
      *>    1985-GR-VI.6.21.4-7,
      *>    1985-SR-IV.6.4.1.4.2-p1, 1985-FMT-VI.6.21.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB440 - PERFORM of an EMPTY procedure range, at --std 85. The full derivation and both
      *> measured arms are in conformance-suite/cases/14.9.28-PERFORM/pb440_perform_empty_range_2023.cob; this is the 85
      *> WITNESS, because the rule is edition-INDEPENDENT and the defect had no edition arm.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.4.2  - "A section consists of a section header followed by zero, one, or more successive
      *>            paragraphs", so EMPTY-SEC is legal and 14.9.28.4 GR4's specified set is empty.
      *> GR4     - "An inline PERFORM statement and an out-of-line PERFORM statement function identically";
      *>            the inline twin of the VARYING phrase is in the 2002, 2014 and 2023 witnesses only, because
      *>            an inline PERFORM's AFTER phrase is a COBOL-2002 relaxation (2002 Annex F.2 item 91,
      *>            kb/Work PB4305), so this 85 witness keeps the out-of-line form alone.
      *> GR13 a) - all induction variables are set to their initialization values BEFORE any transfer, so
      *>            VALUE 7 is erased: A=1,B=1 at entry.
      *> GR13 e) - B walks 1,2,3 and resets to 1 as A is augmented; the statement ends with A=4, B=1.
      *> GR5     - an empty set has no first statement, so no transfer takes place and TAIL-SEC never runs;
      *>            GR8 (the set executed once) and GR9 (three times) both leave N=0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB440EMPTY85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 7.
       01 C PIC 9 VALUE 7.
       01 D PIC 9 VALUE 7.
       01 N PIC 9 VALUE 0.
       01  A-E PIC X.
       01  B-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           PERFORM EMPTY-SEC
                   VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY "OUTOFLINE A=" A-E " B=" B-E
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC
           MOVE N TO N-E
           DISPLAY "THRUBASIC N=" N-E
           MOVE 0 TO N
           PERFORM EMPTY-SEC THRU EMPTY-SEC 3 TIMES
           MOVE N TO N-E
           DISPLAY "THRUTIMES N=" N-E
           STOP RUN.
       EMPTY-SEC SECTION.
       TAIL-SEC SECTION.
       TAIL-P.
           ADD 1 TO N.
