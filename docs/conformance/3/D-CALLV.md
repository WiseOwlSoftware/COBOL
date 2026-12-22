- **D-CALLV — the `--permissive` vendor spellings of a Format 1 CALL's USING phrase** (owner decision). §2023:14.9.4.2 Format 1 prints `[ BY REFERENCE ] { identifier-2 } …` and
  `BY CONTENT { identifier-2 } …` and nothing else (`cite.py --check 14.9.4.2 "Format 1 (Program)"` → OK); BY VALUE,
  a literal or expression argument and OMITTED belong to Format 2, which a CALL selects by writing NESTED or a program-prototype-name. **Strict** refuses each
  with COBOL9500, the standard's verdict. **`--permissive`** reports the same code as a warning, names the spelling, and
  binds it with the Format-2 meaning it spells, for exactly the spellings the CLAUDE.md rule-1 survey finds the
  vendors accept on a CALL naming no prototype: BY VALUE (the Value mode), a BY CONTENT literal or expression and a
  bare literal or expression (a detached BY CONTENT value) — GnuCOBOL accepts all five, IBM Enterprise COBOL and
  Micro Focus BY VALUE and a BY CONTENT literal — and **OMITTED passed BY REFERENCE**, bare (`USING W OMITTED`) or
  written `USING BY REFERENCE OMITTED`, the §2023:14.9.4.4 GR11 omitted argument ("If an OMITTED phrase is specified …
  the omitted-argument condition for that parameter evaluates to true in the called program", OK 11)), which
  GnuCOBOL (`tests/external/gnucobol/tests/testsuite.src/run_misc.at:4415`, `run_file.at:1217`), IBM (its BY
  REFERENCE OMITTED for callable services) and Micro Focus accept. Asked by the owner whether `--permissive` accepts
  OMITTED there, the owner answered: "Yes, permissive accepts". **A function-identifier BY CONTENT** (`USING BY CONTENT FUNCTION
  UPPER-CASE (X)`, or keyword-less after BY CONTENT) is identifier-2 by its spelling and is refused by §2023:14.9.4.3 SR3, which asks "an
  address-identifier or a data item defined in the file, working-storage, local-storage, or linkage section" of every identifier-2 and has
  no BY phrase as its condition, while a function-identifier "references a temporary data item" (§2023:8.4.3.2.4 GR1); §1985:X.5.2.3 SR4 forbids it in words, and
  §2002:14.8.4.2 SR3 and §2014:14.9.4.2 SR3 read as 2023's does. Strict reports COBOL1677. `--permissive` warns and passes the value: cobc 3.2 accepts
  the spelling under `-std=default`, `cobol2014`, `ibm` and `mf` and passes the value, and it is the expression spelling above with a function
  alone in it. The owner's answer names expressions and OMITTED; that it covers a function alone is the implementor's reading. An inline method invocation, SELF,
  EXCEPTION-OBJECT and a report or LINAGE counter meet SR3 no better and are refused under both modes. An OMITTED that a BY CONTENT phrase
  carries over by §2023:14.9.4.4 GR5's transitivity (`USING BY CONTENT W OMITTED`) is refused under both modes: an omitted
  argument has no BY CONTENT value, and cobc 3.2 refuses that spelling too. **At `--std 85`** there is one CALL
  format and no program-prototype CALL to point to, and each of the six spellings is a COBOL-2002 introduction (BY VALUE
  `call-by-value-2002`, OMITTED `omitted-arguments-2002`, a literal or expression `call-literal-expression-argument-2002`,
  the last QUOTED from ISO/IEC 1989:2002 Annex F.2 item 15): strict reports that COBOL0900, once, and `--permissive`
  accepts the vendor spelling there too. IBM Enterprise COBOL lists OMITTED and BY VALUE in CALL among its extensions
  over its ISO 1989:1985 baseline, and HP documents both as HP extensions; asked whether `--std 85 --permissive` accepts
  OMITTED, the owner answered: "permissive accepts it at 85 too". Implemented once, in
  `CallBinder.Format2OnlySpellingOf` (which spellings, reading the carried mode) and `CallBinder.Format1Narrowing`
  (the framing, at every edition: the edition-conformance pass gates no CALL argument spelling); pinned by `conformance-test:FormatOneVendorCallPermissiveTests` and the strict refusals
  `conformance:cases/14.9.4-CALL/pb3996-call-format1-omitted-*`.
