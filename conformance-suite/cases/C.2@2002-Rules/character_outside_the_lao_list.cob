      *>--- conformance-case
      *> id: character_outside_the_lao_list
      *> rules: [2002-GR-C.2.1-T1.17]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4: the extended letters are "characters
      *> from the repertoire specified in Annex C", and the row Lao
      *> of §2002:C.2.1 lists those of its script by ranges. U+0EAF
      *> (lao ellipsis), assigned in Unicode 3.2 already, is of
      *> that script and in no range of the annex.
      *> The text makes it an extended letter in no implementation,
      *> so the word that holds it is illegal whatever the compile-
      *> time character set is (§2002:8.3.1.1). A compiler that
      *> takes every character of the script accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTANNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XຯY PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
