// Power Query (M) for the three BigQuery tables, as stored in the model.
// fact_sales only navigates to the table. dim_store and dim_item add display columns; the cleaning itself happens in SQL.
// To rebuild, change "lucky-wonder-509711-c4" to your own BigQuery project ID.

// ---------- dim_store: County Name (proper case, O'Brien fixed) and store_name in proper case with small fixes ----------
let
  Source = GoogleBigQuery.Database([BillingProject = null, UseStorageApi = null, ConnectionTimeout = null, CommandTimeout = null]),
  #"Navigation 1" = Source{[Name = "lucky-wonder-509711-c4"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Name = "iowa_tactical", Kind = "Schema"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Name = "dim_store", Kind = "Table"]}[Data],
  #"Duplicated column" = Table.DuplicateColumn(#"Navigation 3", "county", "county - Copy"),
  #"Capitalized each word" = Table.TransformColumns(#"Duplicated column", {{"county - Copy", each Text.Proper(_), type nullable text}}),
  #"Renamed columns" = Table.RenameColumns(#"Capitalized each word", {{"county - Copy", "County Name"}}),
  #"Replaced value" = Table.ReplaceValue(#"Renamed columns", "O'brien", "O'Brien", Replacer.ReplaceText, {"County Name"}),
  #"Duplicated column 1" = Table.DuplicateColumn(#"Replaced value", "store_name", "store_name - Copy"),
  #"Removed columns" = Table.RemoveColumns(#"Duplicated column 1", {"store_name - Copy"}),
  #"Capitalized each word 1" = Table.TransformColumns(#"Removed columns", {{"store_name", each Text.Proper(_), type nullable text}}),
  #"Fixed possessive 's" = Table.ReplaceValue(#"Capitalized each word 1", "'S", "'s", Replacer.ReplaceText, {"store_name"}),
  #"Fixed LLC" = Table.ReplaceValue(#"Fixed possessive 's", "Llc", "LLC", Replacer.ReplaceText, {"store_name"}),
  #"Fixed III" = Table.ReplaceValue(#"Fixed LLC", " Iii", " III", Replacer.ReplaceText, {"store_name"}),
  #"Fixed II" = Table.ReplaceValue(#"Fixed III", " Ii", " II", Replacer.ReplaceText, {"store_name"}),
  #"Fixed and" = Table.ReplaceValue(#"Fixed II", " And ", " and ", Replacer.ReplaceText, {"store_name"}),
  #"Fixed BDI" = Table.ReplaceValue(#"Fixed and", "/ Bdi /", "/ BDI /", Replacer.ReplaceText, {"store_name"})
in
  #"Fixed BDI"

// ---------- dim_item: Category (proper case of category_name, Cocktails/RTD fixed) ----------
let
  Source = GoogleBigQuery.Database([BillingProject = null, UseStorageApi = null, ConnectionTimeout = null, CommandTimeout = null]),
  #"Navigation 1" = Source{[Name = "lucky-wonder-509711-c4"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Name = "iowa_tactical", Kind = "Schema"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Name = "dim_item", Kind = "Table"]}[Data],
  #"Duplicated column" = Table.DuplicateColumn(#"Navigation 3", "category_name", "category_name - Copy"),
  #"Capitalized each word" = Table.TransformColumns(#"Duplicated column", {{"category_name - Copy", each Text.Proper(_), type nullable text}}),
  #"Renamed columns" = Table.RenameColumns(#"Capitalized each word", {{"category_name - Copy", "Category"}}),
  #"Replaced value" = Table.ReplaceValue(#"Renamed columns", "Cocktails/Rtd", "Cocktails/RTD", Replacer.ReplaceText, {"Category"})
in
  #"Replaced value"

// ---------- fact_sales: navigation only; sale_dollars set to Fixed decimal number in the model ----------
let
  Source = GoogleBigQuery.Database([BillingProject = null, UseStorageApi = null, ConnectionTimeout = null, CommandTimeout = null]),
  #"Navigation 1" = Source{[Name = "lucky-wonder-509711-c4"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Name = "iowa_tactical", Kind = "Schema"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Name = "fact_sales", Kind = "Table"]}[Data]
in
  #"Navigation 3"
