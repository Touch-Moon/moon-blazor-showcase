using System.Net.Http.Json;

namespace moon_blazor_showcase.Services;

public sealed record UserAddress(string Street, string Suite, string City, string Zipcode);

public sealed record UserCompany(string Name, string CatchPhrase);

public sealed record User(
    int Id,
    string Name,
    string Username,
    string Email,
    string Phone,
    string Website,
    UserAddress Address,
    UserCompany Company
);

public sealed class ApiClient
{
    private readonly HttpClient _http;
    private const string UsersUrl = "https://jsonplaceholder.typicode.com/users";

    public ApiClient(HttpClient http) => _http = http;

    public async Task<IReadOnlyList<User>> GetUsersAsync(CancellationToken ct = default)
        => await _http.GetFromJsonAsync<User[]>(UsersUrl, ct) ?? [];
}
