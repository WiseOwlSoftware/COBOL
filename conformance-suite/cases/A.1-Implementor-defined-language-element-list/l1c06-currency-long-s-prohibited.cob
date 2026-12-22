      *>--- conformance-case
      *> id: l1c06-currency-long-s-prohibited
      *> rules: [DOC-A.1-44, GR-8.1.2-p18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:8.1.2 (A.1 item 44) — the implementor-prohibited non-COBOL
      *>   currency symbol ſ
      *>   cite.py --check 8.1.2 "the implementor shall specify any such
      *>     additional
      *>   characters that are prohibited from use as a currency symbol"
      *>   -> OK  §2023:8.1.2 GR3  (Computer's coded character set)
      *>   cite.py --check 12.3.7.3 "alphabetic characters A, B, C, D,
      *>     E, N, P, R, S, V,
      *>   X, Z, or their lowercase equivalents"  -> OK  §2023:12.3.7.3 SR22
      *>     (Syntax rules)
      *> docs/CONFORMANCE.md DOC-A.1-44: exactly one non-COBOL character
      *>   is prohibited, ſ
      *> (U+017F LATIN SMALL LETTER LONG S), because its invariant
      *>   uppercase is the picture
      *> letter S excluded by SR22 b); it is refused with COBOL0891.
      *>   The bare
      *> single-character form exists in every edition, but the implementor's
      *>   prohibition of additional characters (§2014:8.1.1, §2023:8.1.2) exists from 2014, so
      *>   2014 and 2023 reject; at 85 and 2002 the symbol is legal (kb/Work PB5647,
      *>   pb5647-currency-bare-long-s-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "ſ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
