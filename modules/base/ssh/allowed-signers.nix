let
  path = ".ssh/allowed_signers";
  text = email: key: ''
    sharparam@sharparam.com ${key}
    adam.hellberg@ninetech.com ${key}
  '';
in
{
  den.aspects.ssh.includes = [
    (
      { host, user }:
      # A standalone `user@host` home also binds host/user (den >= 0.19),
      # but its user is a synthetic record without our schema fields.
      # Only real hosts have a class; homes are handled by `{ home }` below.
      if !(host ? class) then
        { }
      else
        {
          homeManager = {
            home.file.${path}.text = text user.email user.ssh.publicKey;
          };
        }
    )
    (
      { home }:
      {
        homeManager = {
          home.file.${path}.text = text home.email home.ssh.publicKey;
        };
      }
    )
  ];
}
