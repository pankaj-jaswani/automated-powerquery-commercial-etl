// ============================================================================
// Reusable Power Query (M) Function: fn_StandardizeDistributorFeed
// Normalizes heterogeneous regional distributor CSV/XLSX feeds with zero VBA
// ============================================================================
(RawTable as table, DistributorCode as text) as table =>
let
    Promoted     = Table.PromoteHeaders(RawTable, [PromoteAllScalars = true]),
    TrimmedCols  = Table.TransformColumnNames(Promoted, each Text.Upper(Text.Trim(_))),
    FilteredRows = Table.SelectRows(TrimmedCols, each [INVOICE_NO] <> null and [INVOICE_NO] <> "" and [INVOICE_NO] <> "TOTAL"),
    Typed        = Table.TransformColumnTypes(
        FilteredRows,
        {
            {"INVOICE_DATE", type date},
            {"INVOICE_NO", type text},
            {"SKU_CODE", type text},
            {"QTY", Int64.Type},
            {"GROSS_AMT", Currency.Type},
            {"SCHEME_DISC", Currency.Type}
        },
        "en-US"
    ),
    AddedDist    = Table.AddColumn(Typed, "ENTITY_CODE", each Text.Upper(Text.Trim(DistributorCode)), type text),
    AddedNetRev  = Table.AddColumn(AddedDist, "NET_REV_AMT", each [GROSS_AMT] - List.Sum({[SCHEME_DISC], 0}), Currency.Type)
in
    AddedNetRev