      *>--- conformance-case
      *> id: pb7028_uniqueness_of_reference_85
      *> rules: [1985-SR-IV.4.3.8.1-1, 1985-SR-IV.4.3.8.1-L2.6,
      *>    1985-SR-IV.4.3.8.6-p3, 1985-FMT-IV.4.3.8.2.2,
      *>    1985-GR-VI.5.15.6-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: uniqueness of reference. §1985:IV.4.3.8.1
      *> (cite.py: OK): "Every user-defined name explicitly referenced
      *> in a COBOL source program must be uniquely referenced because
      *> either: (1) No other name has the identical spelling and
      *> hyphenation." Names that differ only in hyphenation are
      *> different names. A paragraph-name that two sections share is
      *> made unique by qualification: §1985:IV.4.3.8.1 (cite.py: OK):
      *> "A paragraph-name need not be qualified when referred to from
      *> within the same section.", and qualification by a
      *> section-name is written IN or OF without the word SECTION
      *> (format 2). §1985:IV.4.3.8.6 p3 (cite.py: OK): "If references
      *> to a conditional variable require subscripting, reference to
      *> any of its condition-names also requires the same combination
      *> of subscripting."
      *> The data-names AB, A-B, AB-C and A-BC hold 1, 2, 3 and 4.
      *> Sections SA and SB each have a paragraph P; SA has also the
      *> paragraph Q, which performs P without qualifier. FLAG-YES is
      *> a condition-name of the table element FLAG (Y, N, Y).
      *> Derivation: A shows 1 and 2, B shows 3 and 4: the four names
      *> are four items. PERFORM P OF SA shows SA-P, PERFORM P IN SB
      *> shows SB-P (OF and IN are equivalent). PERFORM Q OF SA runs
      *> Q, whose PERFORM P within section SA is SA's paragraph, so
      *> SA-P and then SA-Q show. The condition-name needs the
      *> element's subscript: FLAG-YES (1) is true (C), FLAG-YES (2)
      *> false (D NO), FLAG-YES (3) true (E). SET FLAG-YES (2) TO TRUE
      *> moves Y to the second element, and the condition is true (F).
      *> How it can fail: a compiler that joins A-B with AB, resolves
      *> P in SA to the P of SB, or evaluates a condition-name without
      *> its subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028UNQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB   PIC X VALUE "1".
       01  A-B  PIC X VALUE "2".
       01  AB-C PIC X VALUE "3".
       01  A-BC PIC X VALUE "4".
       01  FLAGV PIC X(3) VALUE "YNY".
       01  FLAGS REDEFINES FLAGV.
           05  FLAG PIC X OCCURS 3 TIMES.
               88  FLAG-YES VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "A " AB " " A-B.
           DISPLAY "B " AB-C " " A-BC.
           PERFORM P OF SA.
           PERFORM P IN SB.
           PERFORM Q OF SA.
           IF FLAG-YES (1) DISPLAY "C YES".
           IF FLAG-YES (2) DISPLAY "D YES" ELSE DISPLAY "D NO".
           IF FLAG-YES (3) DISPLAY "E YES".
           SET FLAG-YES (2) TO TRUE.
           IF FLAG-YES (2) DISPLAY "F YES".
           STOP RUN.
       SA SECTION.
       P.
           DISPLAY "SA-P".
       Q.
           PERFORM P.
           DISPLAY "SA-Q".
       SB SECTION.
       P.
           DISPLAY "SB-P".
