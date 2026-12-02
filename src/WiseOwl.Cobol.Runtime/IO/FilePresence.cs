// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>What an honest probe of a physical file's presence can answer — <b>three</b> states, not two.
/// <para>ISO/IEC 1989:2023 draws the distinction and prices it in two different I-O status values: §2023:9.1.13.6
/// item 5 sets '35' because <i>"an OPEN statement with the INPUT, I-O, or EXTEND phrase is attempted on a file
/// that is not described as optional and the physical file is not present"</i>, while §2023:14.9.27.4 GR3 sets '37'
/// because <i>"the file associated with file-name-1 is present and insufficient authority exists to open the
/// file"</i> — restated as §2023:9.1.13.6 item 6 b), which adds <i>"The ability to detect this is processor
/// dependent"</i>. A BOOLEAN probe cannot express the difference, so it has to invent one of the two answers,
/// and <c>File.Exists</c> invents the wrong one: it swallows every access error and returns false. A present
/// file the process may not observe is then reported to the COBOL program as ABSENT — '35' where the standard
/// requires '37', and for an OPTIONAL file a <i>successful</i> open over an invented empty file (kb/Work PB323;
/// the DELETE FILE twin of the same defect was kb/Work PB140).</para></summary>
public enum FilePresence
{
    /// <summary>The physical file is not present — §2023:9.1.13.6 GR5's '35' for a non-optional INPUT/I-O/EXTEND,
    /// and the condition §2023:14.9.27.4 GR13 and GR17 both open with (<i>"If the file is not present"</i>) for the
    /// OPTIONAL at-end and creation arms.</summary>
    Absent,
    /// <summary>The physical file is present and observable.</summary>
    Present,
    /// <summary>The process was refused the authority even to observe whether the file is there. §2023:14.9.27.4 GR3
    /// and §2023:9.1.13.6 item 6 b) make this '37' — never '35', and never an OPTIONAL file's invented empty one:
    /// a refusal is not evidence of absence.</summary>
    Unauthorized,
}
