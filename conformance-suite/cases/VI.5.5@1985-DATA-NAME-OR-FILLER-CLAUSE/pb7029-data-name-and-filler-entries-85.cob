      *>--- conformance-case
      *> id: pb7029-data-name-and-filler-entries-85
      *> rules: [1985-GR-VI.5.5.1-p1, 1985-SR-VI.5.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.5.1 p1, "A data-name specifies the name of the data item being described. The key word
      *> FILLER may be used to specify a data item which is not referenced explicitly." §1985:VI.5.5.3
      *> SR1, "In the File, Working-Storage, Communication, and Linkage Sections, data-name-1 or the key
      *> word FILLER, if either is specified, must be the first word following the level-number in each
      *> data description entry." The entries below name each item (DN-A, DN-B, DN-C), mark others with
      *> FILLER, and leave others with neither (§1985:VI.5.5.2 shows the clause as optional); in every
      *> entry the name or FILLER is the first word after the level-number. Working-Storage holds DN-REC;
      *> the called program's Linkage Section describes the same record again, with FILLER and without a
      *> name, and shows it. Expected: the group reads "AB-CD:EF" in the caller (DN-A "AB", a FILLER "-",
      *> an unnamed item "CD", a FILLER ":", DN-C "EF"); the subprogram refers to LK-A and LK-C only and
      *> shows "LK-A=AB LK-C=EF".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNFILLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DN-REC.
           05  DN-A PIC XX VALUE "AB".
           05  FILLER PIC X VALUE "-".
           05  PIC XX VALUE "CD".
           05  FILLER PIC X VALUE ":".
           05  DN-C PIC XX VALUE "EF".
       PROCEDURE DIVISION.
       P1.
           DISPLAY DN-REC.
           CALL "DNFSUB" USING DN-REC.
           STOP RUN.
       END PROGRAM DNFILLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNFSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-REC.
           05  LK-A PIC XX.
           05  FILLER PIC X.
           05  PIC XX.
           05  FILLER PIC X.
           05  LK-C PIC XX.
       PROCEDURE DIVISION USING LK-REC.
       S1.
           DISPLAY "LK-A=" LK-A " LK-C=" LK-C.
           EXIT PROGRAM.
       END PROGRAM DNFSUB.
