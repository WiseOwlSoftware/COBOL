# WiseOwl COBOL — Conformance & Processor-Dependent Element Disposition

> **STATUS: LIVE conformance record (ISO/IEC 1989:2023 §2023:4.2.16).** This document is the implementor's user
> documentation required by §2023:4.2.6 (processor-dependent elements), §2023:4.2.7 (optional elements), and §2023:4.2.13
> (obsolete elements): it states, for every processor-dependent language element in Annex A.3 and every optional
> facility this compiler does **not** implement, whether support is claimed. Every syntactically-detectable
> unsupported element is NAMED at compile time. An Annex A.3 **processor-dependent** element draws the warning that the third
> paragraph of §2023:4.2.6 requires where the program keeps its meaning without the element (**COBOL1778**, the STANDARD-1
> phrase; **COBOL2424**, the FLOAT-DECIMAL clause; **COBOL9540**, a CONTINUE AFTER literal finer than a millisecond), and an
> error where it would not (**COBOL0806**, ARITHMETIC IS STANDARD-BINARY; **COBOL1564**, a floating-point usage with no .NET
> type; **COBOL1672**, a code set no device encodes). An Annex A.4 **optional** element for which no support is claimed is
> REFUSED with a named error (§2023:4.2.7 and Annex A.4.1; §5 names the codes). The VALIDATE facility (A.4.14) is claimed; §4
> item 3 documents it. This document is the authoritative catalogue behind them. Default `--std` = COBOL-2023.
