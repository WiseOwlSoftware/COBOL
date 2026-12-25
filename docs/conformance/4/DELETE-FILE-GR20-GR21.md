---
order: 14
---
> ⚖ **DETERMINATION — the DELETE FILE statement's GR20/GR21 are internally contradictory in the printed
> standard (§2023:14.9.10.4)**. Both general rules open "If the execution of the DELETE
> FILE statement is successful" (verified against the PDF text layer, page 638 — not a transcription error),
> yet GR20 c) says "If the ON EXCEPTION phrase is specified in the DELETE FILE statement, any applicable exception
> processing statements are not executed and control is transferred to the imperative-statement-3 specified in the
> ON EXCEPTION phrase." while GR21 b) says "The ON EXCEPTION phrase is ignored, if it is specified." — two
> contradictory outcomes for one successful execution. GR20's CONTENT is plainly the
> UNSUCCESSFUL-execution rule: its d) invokes §2023:9.1.12 "Input-output exception processing" (the unsuccessful-I-O
> machinery), it is the only home for the unsuccessful case (the GR list ends at GR21), and the twin Format-1
> rules pair success/failure the same way. WiseOwl COBOL reads GR20 as governing an UNSUCCESSFUL execution (a
> non-'0x' status: EC per §2023:9.1.13.1 set when enabled, then ON EXCEPTION as the handler, else exception
> processing) and GR21 as the successful case (NOT ON EXCEPTION; ON EXCEPTION ignored) — the reading every
> surveyed implementation takes. Pinned by `conformance:cases/14.9.10-DELETE/pb141_delete_file_ec`,
> `conformance:cases/14.9.10-DELETE/delete_file_each_name_its_own_statement` and `conformance:cases/9.1.13.7-Logic-error-condition-with-unsuccessful-completion/pb140_delete_file_gate`.
>
> **A successful DELETE FILE that raises EC-I-O-WARNING ('05', the file is absent; §2023:14.9.10.4 GR14).** §2023:9.1.13.1
> says, for a status whose first digit is 0 as for every other: "If the statement is a DELETE FILE statement with the ON
> EXCEPTION phrase specified, then the only exception processing statements to be executed are those specified within the ON
> EXCEPTION phrase." So with an ON EXCEPTION phrase written, no USE declarative and no WHEN phrase runs; the exception
> condition is set when its checking is enabled, and control goes to NOT ON EXCEPTION (GR21 b), the ON EXCEPTION phrase being
> ignored. With no ON EXCEPTION phrase the declarative or WHEN phrase runs, and once it has, NOT ON EXCEPTION does not
> (§2023:14.6.13.1.4 items 2 and 3). Pinned by `conformance:cases/9.1.13-I-O-status/GR-9_1_13_1-p5` and the
> `pb3237_delete_file_*` cases of `conformance:cases/14.9.10-DELETE`.
