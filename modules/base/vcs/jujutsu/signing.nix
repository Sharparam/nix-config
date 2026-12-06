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
              programs.jujutsu.settings.signing.key = lib.mkIf (
                user.jujutsu.signingKey != null
              ) user.jujutsu.signingKey;
            };
        }
    )
    (
      { home }:
      {
        homeManager =
          { lib, ... }:
          {
            programs.jujutsu.settings.signing.key = lib.mkIf (
              home.jujutsu.signingKey != null
            ) home.jujutsu.signingKey;
          };
      }
    )
  ];
}
