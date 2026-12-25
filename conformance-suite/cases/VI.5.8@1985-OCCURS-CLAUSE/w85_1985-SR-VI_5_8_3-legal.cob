      *>--- conformance-case
      *> id: w85_1985-SR-VI_5_8_3-legal
      *> rules: [1985-SR-VI.5.8.3-1, 1985-SR-VI.5.8.3-4,
      *>    1985-SR-VI.5.8.3-6, 1985-SR-VI.5.8.3-12,
      *>    1985-GR-VI.5.8.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Rows 1985-SR-VI.5.8.3-1, -4, -6 and -12 (THE OCCURS
      *>   CLAUSE): one program of the legal forms.
      *>   §1985:VI.5.8.3 SR1: "The OCCURS clause must not be
      *>   specified in a data description entry that: a. Has
      *>   a level-number of 01, 66, 77, or 88" (TB is level
      *>   05). §1985:VI.5.8.3 SR4: "Data-name-2 must be
      *>   specified without the subscripting normally
      *>   required." (KEY IS TK names the key with no
      *>   subscript). §1985:VI.5.8.3 SR6: "Data-name-1 must
      *>   describe an integer." (CT, the DEPENDING ON item,
      *>   is PIC 9, an integer). §1985:VI.5.8.3 SR12: "There
      *>   must not be any entry that contains an OCCURS
      *>   clause between the descriptions of the data items
      *>   identified by the data-names in the KEY IS phrase
      *>   and the subject of the entry." (TK is described
      *>   directly within TB, with no OCCURS entry between
      *>   them).
      *> Derivation. The keys 1 2 3 are ascending, so SEARCH
      *>   ALL finds key 2 and shows its value, B (the search
      *>   covers the CT = 3 current occurrences). CT is shown
      *>   through a one-digit item: 3. When CT is 1 only
      *>   occurrence 1 exists, key 1, so the WHEN condition
      *>   cannot be satisfied for any setting of the index
      *>   within the permitted range and the AT END phrase is
      *>   executed (§1985:VI.6.22.4 GR4: "control is passed
      *>   to imperative-statement-1 of the AT END phrase,
      *>   when specified").
      *> How it can fail: a compiler that rejects a form, or
      *>   searches beyond the current number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85OCCUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  CT PIC 9 VALUE 3.
           05  TB OCCURS 1 TO 4 TIMES DEPENDING ON CT
                   ASCENDING KEY IS TK INDEXED BY TX.
               10  TK PIC 9.
               10  TV PIC X.
       01  E-CT PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO CT.
           MOVE "1A" TO TB (1).
           MOVE "2B" TO TB (2).
           MOVE "3C" TO TB (3).
           SET TX TO 1.
           SEARCH ALL TB
               AT END DISPLAY "NOT FOUND"
               WHEN TK (TX) = 2 DISPLAY "FOUND " TV (TX)
           END-SEARCH.
           MOVE CT TO E-CT.
           DISPLAY "COUNT " E-CT.
           MOVE 1 TO CT.
           SEARCH ALL TB
               AT END DISPLAY "NOT FOUND"
               WHEN TK (TX) = 2 DISPLAY "FOUND " TV (TX)
           END-SEARCH.
           STOP RUN.
