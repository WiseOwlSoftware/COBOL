      *>--- conformance-case
      *> id: user_words_of_the_gurmukhi_row
      *> rules: [2014-GR-B.3.1-T1.17]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Gurmukhi:": 0A05-0A0A, 0A0F-0A10,
      *> 0A13-0A28, 0A2A-0A30, 0A32-0A33, 0A35-0A36, 0A38-0A39,
      *> 0A59-0A5C, 0A5E, 0A72-0A74.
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
       PROGRAM-ID. B31GUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ਅਆਇਈਉਊਏਐਓਔਕਖਗਘਙਚਛਜਝਞਟਠਡਢਣਤ-01 PIC X(4) VALUE "G-01".
       01 ਥਦਧਨਪਫਬਭਮਯਰਲਲ਼ਵਸ਼ਸਹਖ਼ਗ਼ਜ਼ੜਫ਼ੲੳੴ-02 PIC X(4) VALUE "G-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ਅਆਇਈਉਊਏਐਓਔਕਖਗਘਙਚਛਜਝਞਟਠਡਢਣਤ-01
           DISPLAY ਥਦਧਨਪਫਬਭਮਯਰਲਲ਼ਵਸ਼ਸਹਖ਼ਗ਼ਜ਼ੜਫ਼ੲੳੴ-02
           STOP RUN.
