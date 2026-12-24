      *>--- conformance-case
      *> id: user_words_of_the_telugu_row
      *> rules: [2014-GR-B.3.1-T1.25]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Telugu:": 0C05-0C0C, 0C0E-0C10,
      *> 0C12-0C28, 0C2A-0C33, 0C35-0C39, 0C60-0C61.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 51 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31TEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 అఆఇఈఉఊఋఌఎఏఐఒఓఔకఖగఘఙచఛజఝఞటఠ-01 PIC X(4) VALUE "T-01".
       01 డఢణతథదధనపఫబభమయరఱలళవశషసహౠౡ-02 PIC X(4) VALUE "T-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY అఆఇఈఉఊఋఌఎఏఐఒఓఔకఖగఘఙచఛజఝఞటఠ-01
           DISPLAY డఢణతథదధనపఫబభమయరఱలళవశషసహౠౡ-02
           STOP RUN.
