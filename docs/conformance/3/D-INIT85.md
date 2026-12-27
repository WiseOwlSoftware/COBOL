- **D-INIT85 — when INITIALIZE identifies identifier-1's subscripts and reference modifier.** INITIALIZE at `--std 85` stores its
  identifier-1 operands one at a time, each receiver identified immediately before its own store, so `INITIALIZE K W(K:1) REPLACING
  NUMERIC DATA BY 2 ALPHANUMERIC DATA BY "Z"` with K = 3 sets K to 2 and then stores the Z at W(2:1): `2 aZcdef`. The general sentence of
  §1985:IV.4.3.8 as amended by X3.23a-1989 evaluates "any subscripting and reference modification" once, "as the first operation of the
  execution of that statement", but only "Unless otherwise specified by the rules for a statement". INITIALIZE specifies otherwise: "all operations are performed as if a
  series of MOVE statements had been written, each of which has an elementary item as its receiving field" (§1985:VI.6.17.4 GR2), set "in the order (left
  to right) of the appearance of identifier-1 in the INITIALIZE statement" (`§1985:VI.6.17.4 GR6`), and a MOVE evaluates "Any length
  evaluation or subscripting associated with identifier-2 ... immediately before the data is moved to the respective data item"
  (`§1985:VI.6.19.4 GR2`), so each implied MOVE identifies its receiver at its own store, the reading D-CORR85 gives the same sentence
  shape of §1985:VI.6.19.4 GR1 for MOVE CORRESPONDING. The reading the other way, that GR2 says nothing of when identifier-1 is identified
  and §1985:IV.4.3.8 therefore freezes every identifier-1 at the statement's start (`2 abZdef`), is not taken; GnuCOBOL 3.2 (`cobc -std=cobol85`) prints `2 aZcdef`, so even were the text silent the order of precedence would hand the
  choice to the same output. From 2002 the text states it outright: `§2023:14.9.20.4 GR3` "the same as if a separate INITIALIZE statement
  had been written for each identifier-1", each implicit statement identifying its operands at its own start (`§2023:14.6.4 GR7`).
  <!-- maintainers: Implemented at `InitializeBinder.cs#Bind` (one `BoundInitialize` per identifier-1 in a `BoundImplicitSeries`, every edition) and the
  re-identification step `DebugTriggerIdentification`/`BoundIdentify.Again` for a debugging section; pinned by
  `conformance:cases/VI.6.17@1985-INITIALIZE-STATEMENT/pb6230_initialize_receiver_identified_at_store_85`. -->
