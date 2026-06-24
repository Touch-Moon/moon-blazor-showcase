Build Pages/Data.razor (+ .razor.css) and Services/ApiClient.cs for a Blazor WebAssembly
(.NET 8) app. ApiClient uses HttpClient to GET a public mock REST endpoint
(https://jsonplaceholder.typicode.com/users) and maps it to a typed C# record. Data.razor
renders the result in the DataGrid component (per contract) with explicit loading, error,
and empty states. Handle exceptions, show a retry. Accessible status messaging (aria-live).
Only touch Pages/Data.razor, its .razor.css, and Services/ApiClient.cs. Do not edit shared
files, Gallery, or NavMenu.
