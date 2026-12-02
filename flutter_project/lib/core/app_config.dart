class AppConfig {
  AppConfig._();

  static const String graphqlEndpoint =
      'https://neuralbiz-back-end.onrender.com/graphql';

  static final Uri graphqlUrl = _parseGraphqlUrl(graphqlEndpoint);

  static final Uri websocketUrl = graphqlUrl.replace(
    scheme: graphqlUrl.scheme == 'https' ? 'wss' : 'ws',
  );

  static Uri _parseGraphqlUrl(String value) {
    final uri = Uri.parse(value.trim());
    if (uri.scheme != 'https' && uri.scheme != 'http') {
      throw StateError('GRAPHQL_URL must use http or https.');
    }
    if (uri.host.isEmpty) {
      throw StateError('GRAPHQL_URL must include a host.');
    }
    return uri;
  }
}
