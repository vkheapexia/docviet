namespace DocViet.SharedKernel;

public enum ErrorType
{
    Validation = 0,
    Unauthenticated = 1,
    Forbidden = 2,
    NotFound = 3,
    Conflict = 4,
    PreconditionFailed = 5,
    RateLimited = 6,
    Unexpected = 7,
}

