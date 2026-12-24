      *>--- conformance-case
      *> id: character_outside_the_malayalam_list
      *> rules: [2002-GR-C.2.1-T1.15]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4: the extended letters are "characters
      *> from the repertoire specified in Annex C", and the row
      *> Malayalam of §2002:C.2.1 lists those of its script by
      *> ranges. U+0D57 (malayalam au length mark), assigned in
      *> Unicode 3.2 already, is of that script and in no range of
      *> the annex.
      *> The text makes it an extended letter in no implementation,
      *> so the word that holds it is illegal whatever the compile-
      *> time character set is (§2002:8.3.1.1). No letter of the
      *> script that Unicode 3.2 has is outside its ranges, so the
      *> test has a mark, inside the word. A compiler that takes
      *> every character of the script accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTANNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XൗY PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
