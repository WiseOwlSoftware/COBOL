      *>--- conformance-case
      *> id: user_words_of_the_devanagari_row
      *> rules: [2014-GR-B.3.1-T1.13]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Devanagari:": 0905-0939, 093D,
      *> 0950, 0958-0961.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 65 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 अआइईउऊऋऌऍऎएऐऑऒओऔकखगघङचछजझञ-01 PIC X(4) VALUE "D-01".
       01 टठडढणतथदधनऩपफबभमयरऱलळऴवशषस-02 PIC X(4) VALUE "D-02".
       01 हऽॐक़ख़ग़ज़ड़ढ़फ़य़ॠॡ-03 PIC X(4) VALUE "D-03".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY अआइईउऊऋऌऍऎएऐऑऒओऔकखगघङचछजझञ-01
           DISPLAY टठडढणतथदधनऩपफबभमयरऱलळऴवशषस-02
           DISPLAY हऽॐक़ख़ग़ज़ड़ढ़फ़य़ॠॡ-03
           STOP RUN.
