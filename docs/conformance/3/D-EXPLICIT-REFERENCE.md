- **D-EXPLICIT-REFERENCE — where a pointer or index item may be named: the omitted-argument condition, and the RETURNING
  phrase of INVOKE (kb/Work PB9354, PB7882)**. Each of the three usages lists the only places its item "may be referenced
  explicitly". §2023:13.18.60.3 SR10: "An index data item may be referenced explicitly only in a SEARCH or SET statement,
  a relation condition, an intrinsic function argument, an inline method invocation argument, the USING phrase of a
  procedure division header, or the USING phrase of a CALL or INVOKE statement"; SR8 and SR9 are the program-pointer and
  data-pointer lists (§2002:13.16.58.2 SR7 to SR9, §2014:13.18.60.2 SR8 to SR10; for the index item at COBOL-85,
  §1985:VI.5.14.3 SR5). WiseOwl COBOL refuses every other place, and admits two that another rule requires.
  - **The omitted-argument condition** (`IF P OMITTED`, §2023:8.8.4.8). It is a simple condition of its own, no relation
    condition, so the lists do not name it. §2023:14.9.4.4 GR12 counts it as a place where a parameter is referenced: "If a
    parameter for which the omitted-argument condition is true is referenced in a called program, except as an argument or
    in the omitted-argument condition, the EC-PROGRAM-ARG-OMITTED exception condition is set to exist" (the same words at
    §2002:14.8.4.3 GR12 and §2014:14.9.4.3 GR12, and for a function at §2023:8.4.3.2.4 GR8). The two rules conflict for a
    formal parameter of one of these usages. **WiseOwl COBOL admits the condition**: it reads nothing of the item, and
    without it an OPTIONAL pointer or index parameter could not be tested for omission at all.
  - **The RETURNING phrase of INVOKE, for an index data item.** The index list names the USING phrase of INVOKE only. A
    method returns an index data item by the standard's own rules: the implicit GET method of a property of class index
    returns one (§2002:13.16.40.3 GR1: "If the subject of this entry is of class index, object, or pointer, the implicit
    definition of this method is as follows", with `PROCEDURE DIVISION RETURNING`; §2023:13.18.42.4 GR1), and COBOL-2014
    and COBOL-2023 speak of it for any method (§2014:9.3.6 GRL3.6, §2023:9.3.6 GRL3.6: "If the invocation specifies a
    returning item and the returning item is usage OBJECT REFERENCE, POINTER or INDEX"). **WiseOwl COBOL admits it.**

  Witnesses: `conformance:cases/13.18.60-USAGE/usage-index-allocated` (a refused place) and
  `unit:NonCobolActivatorLinkageTests` (the omitted-argument condition of a pointer parameter).
