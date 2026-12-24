      *>--- conformance-case
      *> id: user_words_of_the_malayalam_row
      *> rules: [2014-GR-B.3.1-T1.29]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Malayalam:": 0D05-0D0C, 0D0E-0D10,
      *> 0D12-0D28, 0D2A-0D39, 0D60-0D61.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 52 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31MAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 അആഇഈഉഊഋഌഎഏഐഒഓഔകഖഗഘങചഛജഝഞടഠ-01 PIC X(4) VALUE "M-01".
       01 ഡഢണതഥദധനപഫബഭമയരറലളഴവശഷസഹൠൡ-02 PIC X(4) VALUE "M-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY അആഇഈഉഊഋഌഎഏഐഒഓഔകഖഗഘങചഛജഝഞടഠ-01
           DISPLAY ഡഢണതഥദധനപഫബഭമയരറലളഴവശഷസഹൠൡ-02
           STOP RUN.
