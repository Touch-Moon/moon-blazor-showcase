Implement three Blazor (.NET 8) components per COMPONENT-CONTRACT.md exactly: Card,
DataGrid, Modal. Create Shared/Components/<Name>/<Name>.razor and <Name>.razor.css each.
DataGrid takes a generic IEnumerable plus column definitions and renders an accessible
<table> (scope, caption, keyboard). Modal uses role="dialog", aria-modal, focus trap,
Esc to close. Scoped CSS + tokens only. Only touch Shared/Components/Card|DataGrid|Modal.
Do not modify shared files, Gallery, or NavMenu. No TODOs.
