      *>--- conformance-case
      *> id: 1985-GR-VI_3_2-p1-control-85
      *> rules: [1985-GR-VI.3.2-p1, 1985-GR-VI.3.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2 p1: "The name of the program must be given in the
      *> first paragraph, which is the PROGRAM-ID paragraph. The other
      *> paragraphs are optional and may be included in this division at
      *> the user's choice, in order of presentation shown by the
      *> general format below." §1985:VI.3.1 p1: "The Identification
      *> Division is required in a COBOL source program."
      *> The division is there, its first paragraph is PROGRAM-ID, and
      *> AUTHOR (marked, because the paragraph is an obsolete element)
      *> stands before SECURITY as in the format.
      *> The control of 1985-GR-VI_3_2-p1-first-85 and
      *> 1985-GR-VI_3_2-p1-order-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDCTL.
<<     AUTHOR. A PROGRAMMER.
       SECURITY. NONE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "IDENTIFIED".
           STOP RUN.
