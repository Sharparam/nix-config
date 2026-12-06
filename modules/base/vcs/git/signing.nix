{
  den.aspects.base.includes = [
    (
      { host, user }:
      # A standalone `user@host` home also binds host/user (den >= 0.19),
      # but its user is a synthetic record without our schema fields.
      # Only real hosts have a class; homes are handled by `{ home }` below.
      if !(host ? class) then
        { }
      else
        {
          homeManager =
            { lib, ... }:
            {
              programs.git = {
                signing.key = lib.mkIf (user.git.signingKey != null) user.git.signingKey;
              };
            };
        }
    )
    (
      { home }:
      {
        homeManager =
          { lib, ... }:
          {
            programs.git = {
              signing.key = lib.mkIf (home.git.signingKey != null) home.git.signingKey;
            };
          };
      }
    )
  ];
}
