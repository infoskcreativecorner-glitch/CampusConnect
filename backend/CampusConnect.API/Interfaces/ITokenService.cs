using CampusConnect.API.DTOs.Auth;

namespace CampusConnect.API.Interfaces;

public interface ITokenService
{
    (string Token, DateTime ExpiresAtUtc) GenerateAccessToken(AuthUserDto user);
    string GenerateRefreshToken();
    string HashToken(string rawToken);
}
