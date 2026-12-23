      *>--- conformance-case
      *> id: l1c06_currency_non_cobol_symbols
      *> rules: [DOC-A.1-43, DOC-A.1-44, SR-12.3.7.3-20,
      *>    SR-13.18.40.3-3, GR-8.1.2-p18, 2014-SR-12.3.6.2-20,
      *>    2014-DOC-A.1-40, 2014-DOC-A.1-41]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the equivalence of a currency symbol outside the
      *> COBOL character repertoire and the characters prohibited as a
      *> currency symbol are implementor-defined (A.1 items 43 and 44 of
      *> 2023, 40 and 41 of 2014).
      *> Accepted at 2014 and 2023, the editions whose text leaves that
      *> equivalence to the implementor: "If the character specified as
      *> the currency symbol is not a character in the COBOL character
      *> repertoire, any equivalence between that character and any other
      *> character in the computer's compile-time coded character set is
      *> defined by the implementor. In all other cases" the edition's
      *> own case mapping decides (§2023:12.3.7.3 SR20, §2014:12.3.6.2
      *> SR20). Its 2002 twin is l1c06_currency_non_cobol_symbols_2002.
      *> "the implementor shall specify any such additional characters
      *> that are prohibited from use as a currency symbol" (§2023:8.1.2).
      *> The determinations: DOC-A.1-43, two characters outside the
      *> repertoire with one invariant upper case are equivalent;
      *> DOC-A.1-44, no character is prohibited beyond the list of
      *> §2023:12.3.7.3 SR22 and SR27.
      *> Derivation (1.5 under 9.99 is 1.50, the currency STRING as
      *> written before it):
      *>   CI=[CIR1.50]  symbol ⓐ, written Ⓐ: outside the repertoire of
      *>                 both editions, equivalent by DOC-A.1-43.
      *>   EU=[EUR1.50]  symbol é, written É: extended letters, Annex C.
      *>   OM=[OMG1.50]  symbol Ω, written ω: extended letters, Annex C.
      *>   FW=[FWE1.50]  symbol ｅ (full width), written Ｅ: outside the
      *>                 repertoire at 2014 (DOC-A.1-43), extended letters
      *>                 paired by Annex C at 2023. It is not e, so SR27
      *>                 b) does not exclude it, and it is not é.
      *>   EC=[€1.50]    bare CURRENCY SIGN "€", outside the repertoire.
      *>   GB=[GBP1.50]  PICTURE SYMBOL "£", outside the repertoire.
      *>   FZ=[FWZ1.50]  PICTURE SYMBOL full-width "ｚ": not the letter z
      *>                 of SR27 b).
      *>   F0=[FWD1.50]  PICTURE SYMBOL full-width digit "０": SR27 a)
      *>                 excludes the digits 0 through 9 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "CIR" WITH PICTURE SYMBOL "ⓐ"
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é"
           CURRENCY SIGN IS "OMG" WITH PICTURE SYMBOL "Ω"
           CURRENCY SIGN IS "FWE" WITH PICTURE SYMBOL "ｅ"
           CURRENCY SIGN IS "€"
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "£"
           CURRENCY SIGN IS "FWZ" WITH PICTURE SYMBOL "ｚ"
           CURRENCY SIGN IS "FWD" WITH PICTURE SYMBOL "０".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CI PIC Ⓐ9.99.
       01 WS-EU PIC É9.99.
       01 WS-OM PIC ω9.99.
       01 WS-FW PIC Ｅ9.99.
       01 WS-EC PIC €9.99.
       01 WS-GB PIC £9.99.
       01 WS-FZ PIC ｚ9.99.
       01 WS-F0 PIC ０9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-CI.
           MOVE 1.5 TO WS-EU WS-OM WS-FW WS-EC WS-GB WS-FZ WS-F0.
           DISPLAY "CI=[" WS-CI "]".
           DISPLAY "EU=[" WS-EU "]".
           DISPLAY "OM=[" WS-OM "]".
           DISPLAY "FW=[" WS-FW "]".
           DISPLAY "EC=[" WS-EC "]".
           DISPLAY "GB=[" WS-GB "]".
           DISPLAY "FZ=[" WS-FZ "]".
           DISPLAY "F0=[" WS-F0 "]".
           STOP RUN.
