# slack-music-status

Custom package to update Slack status based on currently playing music.

## Authentication

### User-Agent

All requests use a custom User-Agent.

### ListenBrainz

No auth is needed to use the API to get currently playing track information from ListenBrainz.

### Slack

Ideally, an actual Slack app token would be used to communicate with slack.

_However:_ If, like me, you are part of an organization that will not approve a Slack app, you can use your personal
Slack authentication data instead.

Do note that the user token gives _**full access to your Slack account**_.

It's ironic that organizations trying to remove "dangerous" applications actually push their users to use a less secure method to integrate with Slack instead.

### Extracting Slack user token and cookie

Use the [slacktokens][] utility to extract user token and cookie.

[slacktokens]: https://github.com/hraftery/slacktokens
