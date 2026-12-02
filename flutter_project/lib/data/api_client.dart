import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../models/listing.dart';
import 'media_upload_policy.dart';

class AppException implements Exception {
  const AppException(
    this.message, {
    this.code = 'UNKNOWN_ERROR',
    this.statusCode,
    this.retryable = false,
  });

  final String message;
  final String code;
  final int? statusCode;
  final bool retryable;

  String get friendlyMessage {
    if (statusCode == 502 || statusCode == 503 || statusCode == 504) {
      return 'The server is waking up. Please try again shortly.';
    }
    return switch (code) {
      'UNAUTHENTICATED' => 'Please sign in again to continue.',
      'FORBIDDEN' => 'You do not have permission to view this content.',
      'TIMEOUT' => 'The server is waking up. Please try again shortly.',
      'NETWORK_ERROR' => 'We could not reach NeuralBiz. Check your internet connection and retry.',
      'INTERNAL' ||
      'HTTP_500' => 'The server had a problem loading this. Please try again.',
      _ => message,
    };
  }

  String get technicalCode => statusCode != null && statusCode != 200
      ? '$code · HTTP $statusCode'
      : code;

  @override
  String toString() => message;
}

class ApiException extends AppException {
  const ApiException(
    super.message, {
    super.code,
    super.statusCode,
    super.retryable,
  });
}

class ApiUser {
  const ApiUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.country,
    this.location,
    this.interests = const <String>[],
    this.status,
    this.emailVerified,
    this.phoneVerified,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? country;
  final String? location;
  final List<String> interests;
  final String? status;
  final bool? emailVerified;
  final bool? phoneVerified;

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json['id'] as String,
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      country: json['country'] as String?,
      location: json['location'] as String?,
      interests: (json['interests'] as List<dynamic>? ?? const <dynamic>[])
          .map((interest) => interest.toString())
          .toList(),
      status: json['status'] as String?,
      emailVerified: json['emailVerified'] as bool?,
      phoneVerified: json['phoneVerified'] as bool?,
    );
  }
}

class PostAuthor {
  const PostAuthor({
    required this.id,
    required this.fullName,
    this.email = '',
    this.phoneNumber,
    this.location,
    this.isVerified = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? location;
  final bool isVerified;

  factory PostAuthor.fromJson(Map<String, dynamic> json) {
    return PostAuthor(
      id: json['id']?.toString() ?? '',
      fullName: (json['fullName'] ?? json['name']) as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      location: json['location'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
    );
  }
}

class PostProduct {
  const PostProduct({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.unit,
    required this.category,
    this.location,
    this.mediaUrl,
    this.thumbnailUrl,
    required this.mediaType,
  });

  final String id;
  final String name;
  final String? description;
  final double price;
  final String unit;
  final String category;
  final String? location;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final String mediaType;

  factory PostProduct.fromJson(Map<String, dynamic> json) {
    return PostProduct(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '',
      category: json['category'] as String? ?? '',
      location: json['location'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      mediaType: json['mediaType'] as String? ?? 'IMAGE',
    );
  }
}

class PostService {
  const PostService({
    required this.id,
    required this.name,
    this.description,
    required this.category,
    this.location,
    this.price,
    this.availability,
    this.experience,
    this.mediaUrl,
    this.thumbnailUrl,
    required this.mediaType,
    required this.rating,
    required this.reviews,
  });

  final String id;
  final String name;
  final String? description;
  final String category;
  final String? location;
  final String? price;
  final String? availability;
  final String? experience;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final String mediaType;
  final double rating;
  final int reviews;

  factory PostService.fromJson(Map<String, dynamic> json) {
    return PostService(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      category: json['category'] as String? ?? '',
      location: json['location'] as String?,
      price: json['price']?.toString(),
      availability: json['availability'] as String?,
      experience: json['experience'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      mediaType: json['mediaType'] as String? ?? 'IMAGE',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: json['reviews'] as int? ?? 0,
    );
  }
}

class FeedPost {
  const FeedPost({
    required this.id,
    required this.author,
    required this.type,
    this.vertical,
    this.caption,
    this.mediaUrl,
    this.thumbnailUrl,
    required this.mediaType,
    this.status,
    this.rejectionReason,
    this.product,
    this.service,
    this.offering,
    this.media,
    required this.likesCount,
    required this.commentsCount,
    required this.viewsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final PostAuthor author;
  final String type;
  final String? vertical;
  final String? caption;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final String mediaType;
  final String? status;
  final String? rejectionReason;
  final PostProduct? product;
  final PostService? service;
  final Map<String, dynamic>? offering;
  final Map<String, dynamic>? media;
  final int likesCount;
  final int commentsCount;
  final int viewsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isVideo {
    if (media != null && media!['hasVideo'] == true) return true;
    return mediaType.toUpperCase() == 'VIDEO';
  }

  factory FeedPost.fromJson(Map<String, dynamic> json) {
    final rawOwner = (json['author'] ?? json['owner']) as Map<String, dynamic>;
    final owner = <String, dynamic>{
      ...rawOwner,
      'location': rawOwner['location'] ?? json['county'],
    };
    final mediaItems = (json['media'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
    final type = (json['type'] as String? ?? 'GENERAL').toUpperCase();
    final selectedMedia = type == 'SERVICE'
        ? mediaItems.where((item) => item['kind'] == 'VIDEO').firstOrNull
        : mediaItems.firstOrNull;
    final product = json['product'] as Map<String, dynamic>?;
    final service = json['service'] as Map<String, dynamic>?;
    final flatProduct = type == 'PRODUCT'
        ? <String, dynamic>{
            'id': json['id'],
            'name': json['title'],
            'description': json['description'],
            'price': json['price'],
            'unit': json['priceUnit'] ?? '',
            'category': json['category'],
            'location': json['county'],
            'mediaUrl': selectedMedia?['url'],
            'thumbnailUrl': selectedMedia?['thumbnailUrl'],
            'mediaType': selectedMedia?['kind'] ?? 'IMAGE',
          }
        : null;
    final flatService = type == 'SERVICE'
        ? <String, dynamic>{
            'id': json['id'],
            'name': json['title'],
            'description': json['description'],
            'category': json['category'],
            'location': json['county'],
            'price': json['price'],
            'mediaUrl': selectedMedia?['url'],
            'thumbnailUrl': selectedMedia?['thumbnailUrl'],
            'mediaType': selectedMedia?['kind'] ?? 'VIDEO',
          }
        : null;
    return FeedPost(
      id: json['id']?.toString() ?? '',
      author: PostAuthor.fromJson(owner),
      type: type,
      vertical: json['sector'] as String?,
      caption:
          (json['caption'] ?? json['description'] ?? json['title']) as String?,
      mediaUrl: selectedMedia?['url'] as String?,
      thumbnailUrl: selectedMedia?['thumbnailUrl'] as String?,
      mediaType: selectedMedia?['kind'] as String? ?? 'IMAGE',
      status: json['status'] as String?,
      rejectionReason: json['rejectionReason'] as String?,
      product: product != null || flatProduct != null
          ? PostProduct.fromJson(product ?? flatProduct!)
          : null,
      service: service != null || flatService != null
          ? PostService.fromJson(service ?? flatService!)
          : null,
      offering: json['offering'] as Map<String, dynamic>?,
      media: selectedMedia,
      likesCount: json['likesCount'] as int? ?? 0,
      commentsCount: json['commentsCount'] as int? ?? 0,
      viewsCount: json['viewsCount'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class PageInfo {
  const PageInfo({required this.hasNextPage, this.endCursor});

  final bool hasNextPage;
  final String? endCursor;

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      endCursor: json['endCursor'] as String?,
    );
  }
}

class MarketMedia {
  const MarketMedia({
    required this.id,
    required this.kind,
    required this.url,
    this.thumbnailUrl,
    this.hlsUrl,
    required this.status,
  });

  final String id;
  final String kind;
  final String url;
  final String? thumbnailUrl;
  final String? hlsUrl;
  final String status;

  factory MarketMedia.fromJson(Map<String, dynamic> json) => MarketMedia(
    id: json['id']?.toString() ?? '',
    kind: json['kind']?.toString() ?? '',
    url: json['url']?.toString() ?? '',
    thumbnailUrl: json['thumbnailUrl'] as String?,
    hlsUrl: json['hlsUrl'] as String?,
    status: json['status']?.toString() ?? '',
  );
}

class MarketPost {
  const MarketPost({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    required this.sector,
    required this.category,
    required this.county,
    this.price,
    this.priceUnit,
    this.quantityAvailable,
    required this.isBarterAvailable,
    required this.priceNegotiable,
    required this.status,
    required this.ownerId,
    required this.ownerName,
    required this.media,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String? description;
  final String sector;
  final String category;
  final String county;
  final double? price;
  final String? priceUnit;
  final String? quantityAvailable;
  final bool isBarterAvailable;
  final bool priceNegotiable;
  final String status;
  final String ownerId;
  final String ownerName;
  final List<MarketMedia> media;
  final DateTime createdAt;

  String? get videoAssetId =>
      media.where((item) => item.kind.toUpperCase() == 'VIDEO').firstOrNull?.id;

  String? get videoStatus => media
      .where((item) => item.kind.toUpperCase() == 'VIDEO')
      .firstOrNull
      ?.status;

  factory MarketPost.fromJson(Map<String, dynamic> json) {
    final owner = json['owner'] as Map<String, dynamic>? ?? const {};
    return MarketPost(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description'] as String?,
      sector: json['sector']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      county: json['county']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble(),
      priceUnit: json['priceUnit'] as String?,
      quantityAvailable: json['quantityAvailable'] as String?,
      isBarterAvailable: json['isBarterAvailable'] as bool? ?? false,
      priceNegotiable: json['priceNegotiable'] as bool? ?? false,
      status: json['status']?.toString() ?? 'ACTIVE',
      ownerId: owner['id']?.toString() ?? '',
      ownerName: (owner['fullName'] ?? owner['name'])?.toString() ?? '',
      media: (json['media'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(MarketMedia.fromJson)
          .toList(growable: false),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  Listing toListing() {
    final video = media
        .where((item) => item.kind.toUpperCase() == 'VIDEO')
        .firstOrNull;
    final imageUrls = media
        .where((item) => item.kind.toUpperCase() == 'IMAGE')
        .map((item) => item.url)
        .where((url) => url.isNotEmpty)
        .toList(growable: false);
    return Listing(
      id: id,
      type: type.toUpperCase() == 'SERVICE'
          ? ListingType.service
          : ListingType.product,
      sector: sector.toUpperCase() == 'AGRICULTURE'
          ? Sector.agriculture
          : Sector.business,
      category: category,
      title: title,
      description: description ?? '',
      price: price,
      priceNegotiable: priceNegotiable,
      priceUnit: priceUnit,
      quantityAvailable: quantityAvailable,
      county: county,
      location: county,
      imageUrls: imageUrls,
      videoUrl: video?.hlsUrl ?? video?.url,
      status: status.toUpperCase() == 'HIDDEN'
          ? ListingStatus.hidden
          : status.toUpperCase() == 'ARCHIVED'
          ? ListingStatus.archived
          : ListingStatus.active,
      owner: ListingOwner(id: ownerId, displayName: ownerName),
      createdAt: createdAt,
      updatedAt: createdAt,
      videoStatus: video?.status,
      videoThumbnailUrl: video?.thumbnailUrl,
      videoAssetId: video?.id,
      mediaAssetIds: media.map((item) => item.id).toList(growable: false),
    );
  }
}

class MarketConnection {
  const MarketConnection({required this.posts, required this.pageInfo});

  final List<MarketPost> posts;
  final PageInfo pageInfo;

  factory MarketConnection.fromJson(Map<String, dynamic> json) =>
      MarketConnection(
        posts: (json['edges'] as List<dynamic>? ?? const <dynamic>[])
            .map(
              (edge) => MarketPost.fromJson(
                (edge as Map<String, dynamic>)['node'] as Map<String, dynamic>,
              ),
            )
            .toList(growable: false),
        pageInfo: PageInfo.fromJson(
          json['pageInfo'] as Map<String, dynamic>? ?? const {},
        ),
      );
}

class PostEdge {
  const PostEdge({required this.node, required this.cursor});

  final FeedPost node;
  final String cursor;

  factory PostEdge.fromJson(Map<String, dynamic> json) {
    return PostEdge(
      node: FeedPost.fromJson(json['node'] as Map<String, dynamic>),
      cursor: json['cursor'] as String,
    );
  }
}

class FeedConnection {
  const FeedConnection({required this.edges, required this.pageInfo});

  final List<PostEdge> edges;
  final PageInfo pageInfo;

  factory FeedConnection.fromJson(Map<String, dynamic> json) {
    return FeedConnection(
      edges: (json['edges'] as List<dynamic>? ?? const <dynamic>[])
          .map((edge) => PostEdge.fromJson(edge as Map<String, dynamic>))
          .toList(),
      pageInfo: PageInfo.fromJson(json['pageInfo'] as Map<String, dynamic>),
    );
  }
}

class AuthPayload {
  const AuthPayload({
    this.accessToken,
    this.refreshToken,
    this.verificationRequired,
    this.message,
    required this.user,
  });

  final String? accessToken;
  final String? refreshToken;
  final bool? verificationRequired;
  final String? message;
  final ApiUser user;

  factory AuthPayload.fromJson(Map<String, dynamic> json) {
    return AuthPayload(
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      verificationRequired: json['verificationRequired'] as bool?,
      message: json['message'] as String?,
      user: ApiUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class ApiClient {
  ApiClient({http.Client? client, Dio? mediaDio, this._accessToken})
    : _client = client ?? http.Client(),
      _mediaDio = mediaDio ?? Dio();

  // --- REAL BACKEND CALL (disabled for offline UI development) ---
  static Uri get endpoint => Uri.parse(AppConfig.graphqlEndpoint);
  // --- END REAL BACKEND CALL ---

  final http.Client _client;
  final Dio _mediaDio;
  String? _accessToken;
  Future<void>? _warmUpFuture;

  set accessToken(String? value) {
    _accessToken = value;
  }

  Future<AuthPayload> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    String? verificationMethod,
  }) async {
    final result = await _request(
      r'''
        mutation Register($input: RegisterInput!) {
          register(input: $input) {
            accessToken
            refreshToken
            verificationRequired
            message
            user {
              id
              fullName
              email
              phoneNumber
              country
              location
              interests
              status
              emailVerified
              phoneVerified
            }
          }
        }
      ''',
      {
        'input': {
          'fullName': fullName,
          'email': email,
          'phoneNumber': phoneNumber,
          'verificationMethod': verificationMethod ?? 'EMAIL',
        },
      },
    );
    return AuthPayload.fromJson(result['register'] as Map<String, dynamic>);
  }

  Future<AuthPayload> verifyRegistration({
    required String userId,
    required String code,
  }) async {
    final result = await _request(
      r'''
        mutation VerifyRegistration($input: VerifyRegistrationInput!) {
          verifyRegistration(input: $input) {
            accessToken
            refreshToken
            verificationRequired
            message
            user {
              id
              fullName
              email
              phoneNumber
              country
              location
              interests
              status
              emailVerified
              phoneVerified
            }
          }
        }
      ''',
      {
        'input': {'userId': userId, 'code': code},
      },
    );
    return AuthPayload.fromJson(
      result['verifyRegistration'] as Map<String, dynamic>,
    );
  }

  Future<AuthPayload> resendVerificationCode({
    String? userId,
    String? email,
    String? verificationMethod,
  }) async {
    final result = await _request(
      r'''
        mutation ResendVerificationCode($input: ResendVerificationCodeInput!) {
          resendVerificationCode(input: $input) {
            accessToken
            refreshToken
            verificationRequired
            message
            user {
              id
              fullName
              email
              phoneNumber
              country
              location
              interests
              status
              emailVerified
              phoneVerified
            }
          }
        }
      ''',
      {
        'input': {
          'userId': userId,
          'email': email,
          'verificationMethod': ?verificationMethod,
        },
      },
    );
    return AuthPayload.fromJson(
      result['resendVerificationCode'] as Map<String, dynamic>,
    );
  }

  Future<AuthPayload> completePasswordSetup({
    required String userId,
    required String password,
  }) async {
    final result = await _request(
      r'''
        mutation CompletePasswordSetup($input: CompletePasswordSetupInput!) {
          completePasswordSetup(input: $input) {
            accessToken
            refreshToken
            verificationRequired
            message
            user {
              id
              fullName
              email
              phoneNumber
              country
              location
              interests
              status
              emailVerified
              phoneVerified
            }
          }
        }
      ''',
      {
        'input': {'userId': userId, 'password': password},
      },
    );
    return AuthPayload.fromJson(
      result['completePasswordSetup'] as Map<String, dynamic>,
    );
  }

  Future<AuthPayload> completeProfile({
    required String userId,
    required String fullName,
    String? country,
    String? location,
    List<String>? interests,
  }) async {
    final result = await _request(
      r'''
        mutation CompleteProfile($input: CompleteProfileInput!) {
          completeProfile(input: $input) {
            accessToken
            refreshToken
            verificationRequired
            message
            user {
              id
              fullName
              email
              phoneNumber
              country
              location
              interests
              status
              emailVerified
              phoneVerified
            }
          }
        }
      ''',
      {
        'input': {
          'userId': userId,
          'fullName': fullName,
          'country': country,
          'location': location,
          'interests': interests,
        },
      },
    );
    return AuthPayload.fromJson(
      result['completeProfile'] as Map<String, dynamic>,
    );
  }

  Future<AuthPayload> login({
    required String identifier,
    required String password,
  }) async {
    final result = await _request(
      r'''
        mutation Login($input: LoginInput!) {
          login(input: $input) {
            accessToken
            refreshToken
            verificationRequired
            message
            user {
              id
              fullName
              email
              phoneNumber
              country
              location
              interests
              status
              emailVerified
              phoneVerified
            }
          }
        }
      ''',
      {
        'input': {'identifier': identifier, 'password': password},
      },
    );
    return AuthPayload.fromJson(result['login'] as Map<String, dynamic>);
  }

  Future<AuthPayload> refreshSession({required String refreshToken}) async {
    final result = await _request(
      r'''
        mutation RefreshSession($input: RefreshSessionInput!) {
          refreshSession(input: $input) {
            accessToken
            refreshToken
            verificationRequired
            message
            user {
              id
              fullName
              email
              phoneNumber
              country
              location
              interests
              status
              emailVerified
              phoneVerified
            }
          }
        }
      ''',
      {
        'input': {'refreshToken': refreshToken},
      },
    );
    return AuthPayload.fromJson(
      result['refreshSession'] as Map<String, dynamic>,
    );
  }

  Future<String> logout({required String refreshToken}) async {
    final result = await _request(
      r'''
        mutation Logout($input: LogoutInput!) {
          logout(input: $input)
        }
      ''',
      {
        'input': {'refreshToken': refreshToken},
      },
    );

    return result['logout'] as String;
  }

  Future<ApiUser> me() async {
    final result = await _request(r'''
        query Me {
          me {
            id
            fullName
            email
            phoneNumber
            country
            location
            interests
            status
            emailVerified
            phoneVerified
          }
        }
      ''', const {});

    return ApiUser.fromJson(result['me'] as Map<String, dynamic>);
  }

  Future<FeedConnection> getHomeFeed({
    int first = 20,
    String? after,
    String? tab,
  }) async {
    await warmUp();
    final result = await _requestWithRetry(
      r'''
        query HomeFeed($tab: FeedTab, $first: Int, $after: String) {
          homeFeed(tab: $tab, first: $first, after: $after) {
            edges {
              node {
                id type title description sector category county price
                isBarterAvailable
                status
                createdAt
                updatedAt
                owner { id fullName name avatar }
                media { id kind url thumbnailUrl hlsUrl status }
              }
              cursor
            }
            pageInfo {
              hasNextPage
              endCursor
            }
          }
        }
      ''',
      {'first': first, 'after': ?after, 'tab': ?tab},
    );

    return FeedConnection.fromJson(result['homeFeed'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> playback({required String postId}) async {
    final result = await _request(
      r'''
        query Playback($postId: ID!) {
          playback(postId: $postId) {
            hlsUrl
            durationSec
            expiresAt
          }

        }
      ''',
      {'postId': postId},
    );

    return result['playback'] as Map<String, dynamic>;
  }

  Future<String> createServiceOffering({
    required String title,
    required String category,
    required String vertical,
    required String county,
    String? description,
    List<String> skills = const <String>[],
    int yearsExperience = 0,
    double? startingPrice,
    String? priceUnit,
    String? demoAssetId,
  }) async {
    final input = <String, dynamic>{
      'title': title,
      'category': category,
      'vertical': vertical,
      'county': county,
      'skills': skills,
      'yearsExperience': yearsExperience,
      if (description != null && description.isNotEmpty)
        'description': description,
      'startingPrice': ?startingPrice,
      if (priceUnit != null && priceUnit.isNotEmpty) 'priceUnit': priceUnit,
      'demoAssetId': ?demoAssetId,
    };
    final result = await _request(
      r'''
        mutation CreateServiceOffering($input: CreateServiceOfferingInput!) {
          createServiceOffering(input: $input)
        }
      ''',
      {'input': input},
    );
    return result['createServiceOffering'] as String;
  }

  Future<Map<String, dynamic>> searchUsers({
    String? query,
    int first = 20,
    String? after,
  }) async {
    final result = await _request(
      r'''
        query SearchUsers($query: String, $first: Int, $after: String) {
          searchUsers(query: $query, first: $first, after: $after) {
            users {
              id
              user {
                id
                fullName
                location
                county
                interests
                emailVerified
                phoneVerified
                isVerified
              }
              connectionStatus
              connectionRequestId
            }
            hasNextPage
            endCursor
          }
        }
      ''',
      {'query': query, 'first': first, 'after': after},
    );
    return result['searchUsers'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> sendConnectionRequest({
    required String receiverId,
  }) async {
    final result = await _request(
      r'''
        mutation SendConnectionRequest($receiverId: ID!) {
          sendConnectionRequest(receiverId: $receiverId) {
            id
            sender {
              id
              fullName
              location
              county
              interests
              emailVerified
              phoneVerified
              isVerified
            }
            receiver {
              id
              fullName
              location
              county
              interests
              emailVerified
              phoneVerified
              isVerified
            }
            status
            createdAt
            updatedAt
          }
        }
      ''',
      {'receiverId': receiverId},
    );
    return result['sendConnectionRequest'] as Map<String, dynamic>;
  }

  Future<String> cancelConnectionRequest({required String requestId}) async {
    final result = await _request(
      r'''
        mutation CancelConnectionRequest($requestId: ID!) {
          cancelConnectionRequest(requestId: $requestId)
        }
      ''',
      {'requestId': requestId},
    );
    return result['cancelConnectionRequest'] as String;
  }

  Future<String> acceptConnectionRequest({required String requestId}) async {
    final result = await _request(
      r'''
        mutation AcceptConnectionRequest($requestId: ID!) {
          acceptConnectionRequest(requestId: $requestId)
        }
      ''',
      {'requestId': requestId},
    );
    return result['acceptConnectionRequest'] as String;
  }

  Future<String> rejectConnectionRequest({required String requestId}) async {
    final result = await _request(
      r'''
        mutation RejectConnectionRequest($requestId: ID!) {
          rejectConnectionRequest(requestId: $requestId)
        }
      ''',
      {'requestId': requestId},
    );
    return result['rejectConnectionRequest'] as String;
  }

  Future<Map<String, dynamic>> getPendingRequests({
    String type = 'all',
    int first = 20,
    String? after,
  }) async {
    final result = await _request(
      r'''
        query PendingRequests($type: String, $first: Int, $after: String) {
          pendingRequests(type: $type, first: $first, after: $after) {
            requests {
              id
              sender {
                id
                fullName
                location
                county
                interests
                emailVerified
                phoneVerified
                isVerified
              }
              receiver {
                id
                fullName
                location
                county
                interests
                emailVerified
                phoneVerified
                isVerified
              }
              status
              createdAt
              updatedAt
            }
            hasNextPage
            endCursor
          }
        }
      ''',
      {'type': type, 'first': first, 'after': after},
    );
    return result['pendingRequests'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getConnections({
    int first = 20,
    String? after,
  }) async {
    final result = await _request(
      r'''
        query Connections($first: Int, $after: String) {
          connections(first: $first, after: $after) {
            connections {
              id
              user {
                id
                fullName
                location
                county
                interests
                emailVerified
                phoneVerified
                isVerified
              }
              createdAt
            }
            hasNextPage
            endCursor
          }
        }
      ''',
      {'first': first, 'after': after},
    );
    return result['connections'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> opportunityInsights({
    int first = 20,
    String? after,
  }) async {
    await warmUp();
    final result = await _request(
      r'''
        query OpportunityInsights($first: Int, $after: String) {
          opportunityInsights(first: $first, after: $after) {
            insights {
              id
              key
              vertical
              category
              region
              score
              payload
              postId
              createdAt
            }
            hasNextPage
            endCursor
          }
        }
      ''',
      {'first': first, 'after': ?after},
    );

    return result['opportunityInsights'] as Map<String, dynamic>;
  }

  Future<String> createProduct({
    required String name,
    required double price,
    required String unit,
    required String category,
    required String sellerId,
    String? description,
    String? location,
    String? mediaUrl,
    String? thumbnailUrl,
    String? mediaType,
  }) async {
    final result = await _request(
      r'''
        mutation CreateProduct(
          $name: String!
          $price: Float!
          $unit: String!
          $category: String!
          $sellerId: String!
          $description: String
          $location: String
          $mediaUrl: String
          $thumbnailUrl: String
          $mediaType: MediaType
        ) {
          createProduct(
            name: $name
            price: $price
            unit: $unit
            category: $category
            sellerId: $sellerId
            description: $description
            location: $location
            mediaUrl: $mediaUrl
            thumbnailUrl: $thumbnailUrl
            mediaType: $mediaType
          )
        }
      ''',
      {
        'name': name,
        'price': price,
        'unit': unit,
        'category': category,
        'sellerId': sellerId,
        'description': ?description,
        'location': ?location,
        'mediaUrl': ?mediaUrl,
        'thumbnailUrl': ?thumbnailUrl,
        'mediaType': ?mediaType,
      },
    );

    return result['createProduct'] as String;
  }

  Future<String> createPost({
    required String authorId,
    required String type,
    String? caption,
    String? mediaUrl,
    String? thumbnailUrl,
    String? mediaType,
    String? productId,
    String? serviceId,
  }) async {
    final result = await _request(
      r'''
        mutation CreatePost(
          $authorId: String!
          $type: PostType!
          $caption: String
          $mediaUrl: String
          $thumbnailUrl: String
          $mediaType: MediaType
          $productId: String
          $serviceId: String
        ) {
          createPost(
            authorId: $authorId
            type: $type
            caption: $caption
            mediaUrl: $mediaUrl
            thumbnailUrl: $thumbnailUrl
            mediaType: $mediaType
            productId: $productId
            serviceId: $serviceId
          )
        }
      ''',
      {
        'authorId': authorId,
        'type': type,
        'caption': ?caption,
        'mediaUrl': ?mediaUrl,
        'thumbnailUrl': ?thumbnailUrl,
        'mediaType': ?mediaType,
        'productId': ?productId,
        'serviceId': ?serviceId,
      },
    );

    return result['createPost'] as String;
  }

  Future<String> createService({
    required String name,
    required String category,
    required String providerId,
    String? description,
    String? location,
    String? price,
    String? availability,
    String? experience,
    String? mediaUrl,
    String? thumbnailUrl,
    String? mediaType,
  }) async {
    final result = await _request(
      r'''
        mutation CreateService(
          $name: String!
          $category: String!
          $providerId: String!
          $description: String
          $location: String
          $price: String
          $availability: String
          $experience: String
          $mediaUrl: String
          $thumbnailUrl: String
          $mediaType: MediaType
        ) {
          createService(
            name: $name
            category: $category
            providerId: $providerId
            description: $description
            location: $location
            price: $price
            availability: $availability
            experience: $experience
            mediaUrl: $mediaUrl
            thumbnailUrl: $thumbnailUrl
            mediaType: $mediaType
          )
        }
      ''',
      {
        'name': name,
        'category': category,
        'providerId': providerId,
        'description': ?description,
        'location': ?location,
        'price': ?price,
        'availability': ?availability,
        'experience': ?experience,
        'mediaUrl': ?mediaUrl,
        'thumbnailUrl': ?thumbnailUrl,
        'mediaType': ?mediaType,
      },
    );

    return result['createService'] as String;
  }

  Future<Map<String, dynamic>> uploadMedia({
    required String path,
    required String kind,
    CancelToken? cancelToken,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    if (_accessToken == null) {
      throw const ApiException(
        'Please log in to upload media.',
        code: 'UNAUTHENTICATED',
      );
    }
    final file = File(path);
    if (!await file.exists()) {
      throw const ApiException(
        'The selected media file no longer exists.',
        code: 'BAD_USER_INPUT',
      );
    }
    final size = await file.length();
    if (size == 0) {
      throw const ApiException(
        'The selected media file is empty.',
        code: 'BAD_USER_INPUT',
      );
    }
    final normalizedKind = kind.toUpperCase();
    final int maxBytes;
    try {
      maxBytes = MediaUploadPolicy.maxBytesForKind(normalizedKind);
    } on ArgumentError {
      throw ApiException(
        'Unsupported media type: $kind.',
        code: 'BAD_USER_INPUT',
      );
    }
    if (size > maxBytes) {
      final limit = normalizedKind == 'IMAGE' ? '5 MB' : '100 MB';
      throw ApiException(
        '$normalizedKind files must be no larger than $limit.',
        code: 'MEDIA_TOO_LARGE',
        statusCode: 413,
      );
    }

    final timeout = MediaUploadPolicy.timeoutForBytes(size);
    final response = await _uploadMediaRequest(
      path: path,
      kind: normalizedKind,
      timeout: timeout,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
    );
    Object? decodedBody;
    try {
      decodedBody = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
    } on FormatException {
      decodedBody = null;
    }
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      final message = decodedBody is Map<String, dynamic>
          ? decodedBody['message']?.toString()
          : null;
      throw ApiException(
        message ?? 'Media upload failed (HTTP $statusCode).',
        code: 'HTTP_$statusCode',
        statusCode: statusCode,
      );
    }
    if (decodedBody is! Map<String, dynamic>) {
      throw const ApiException(
        'The media service returned an invalid response.',
        code: 'INVALID_RESPONSE',
      );
    }
    if (decodedBody['assetId'] is! String ||
        (decodedBody['assetId'] as String).isEmpty) {
      throw const ApiException(
        'The media service did not return an asset ID.',
        code: 'INVALID_RESPONSE',
      );
    }
    return Map<String, dynamic>.from(decodedBody);
  }

  Future<Response<dynamic>> _uploadMediaRequest({
    required String path,
    required String kind,
    required Duration timeout,
    CancelToken? cancelToken,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      return await _mediaDio.postUri<dynamic>(
        AppConfig.graphqlUrl.resolve('/media/upload'),
        data: FormData.fromMap({
          'kind': kind,
          'file': await MultipartFile.fromFile(path),
        }),
        options: Options(
          headers: {'Authorization': 'Bearer $_accessToken'},
          connectTimeout: const Duration(seconds: 30),
          sendTimeout: timeout,
          receiveTimeout: timeout,
          validateStatus: (status) => status != null,
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        throw const ApiException('Upload canceled.', code: 'UPLOAD_CANCELLED');
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const ApiException(
          'The upload timed out. Check your connection and retry.',
          code: 'TIMEOUT',
          retryable: true,
        );
      }
      if (error.type == DioExceptionType.connectionError ||
          error.error is SocketException) {
        throw const ApiException(
          'Could not reach NeuralBiz. Check your internet connection and retry.',
          code: 'NETWORK_ERROR',
          retryable: true,
        );
      }
      throw ApiException(
        error.message ?? 'Media upload failed.',
        code: 'UPLOAD_FAILED',
      );
    } on FileSystemException {
      throw const ApiException(
        'The selected media file is no longer available.',
        code: 'BAD_USER_INPUT',
      );
    }
  }

  Future<MarketConnection> getMarketPosts({
    String? type,
    String? sector,
    String? category,
    String? county,
    String? search,
    double? minPrice,
    double? maxPrice,
    int first = 20,
    String? after,
  }) async {
    await warmUp();
    final result = await _requestWithRetry(
      r'''
        query MarketPosts(
          $type: PostType, $sector: Sector, $category: String, $county: String,
          $search: String, $minPrice: Float, $maxPrice: Float,
          $first: Int, $after: String
        ) {
          posts(
            type: $type, sector: $sector, category: $category, county: $county,
            search: $search, minPrice: $minPrice, maxPrice: $maxPrice,
            first: $first, after: $after
          ) {
            edges {
              cursor
              node {
                id type title description sector category county price priceUnit quantityAvailable priceNegotiable isBarterAvailable status createdAt
                owner { id name fullName avatar }
                media { id kind url thumbnailUrl hlsUrl status }
              }
            }
            pageInfo { hasNextPage endCursor }
          }
        }
      ''',
      {
        'type': ?type,
        'sector': ?sector,
        'category': ?category,
        'county': ?county,
        'first': first,
        if (search != null && search.isNotEmpty) 'search': search,
        'minPrice': ?minPrice,
        'maxPrice': ?maxPrice,
        'after': ?after,
      },
    );
    return MarketConnection.fromJson(result['posts'] as Map<String, dynamic>);
  }

  Future<MarketPost> createMarketPost({
    required String type,
    required String title,
    required String description,
    required String sector,
    required String category,
    required String county,
    double? price,
    String? priceUnit,
    String? quantityAvailable,
    String? availability,
    int? yearsExperience,
    bool priceNegotiable = false,
    bool isBarterAvailable = false,
    List<String> mediaAssetIds = const [],
  }) async {
    final result = await _request(
      r'''
        mutation CreateMarketPost($input: CreatePostInput!) {
          createPost(input: $input) {
            id type title description sector category county price priceUnit quantityAvailable priceNegotiable isBarterAvailable status createdAt
            owner { id name fullName avatar }
            media { id kind url thumbnailUrl hlsUrl status }
          }
        }
      ''',
      {
        'input': {
          'type': type,
          'title': title,
          'description': description,
          'sector': sector,
          'category': category,
          'county': county,
          'price': ?price,
          'priceUnit': ?priceUnit,
          'quantityAvailable': ?quantityAvailable,
          'availability': ?availability,
          'yearsExperience': ?yearsExperience,
          'priceNegotiable': priceNegotiable,
          'isBarterAvailable': isBarterAvailable,
          'mediaAssetIds': mediaAssetIds,
        },
      },
    );
    return MarketPost.fromJson(result['createPost'] as Map<String, dynamic>);
  }

  Future<MarketPost> updateMarketPost({
    required String id,
    required List<String> mediaAssetIds,
  }) async {
    final result = await _request(
      r'''
        mutation UpdateMarketPost($input: UpdatePostInput!) {
          updatePost(input: $input) {
            id type title description sector category county price priceUnit quantityAvailable priceNegotiable isBarterAvailable status createdAt
            owner { id name fullName avatar }
            media { id kind url thumbnailUrl hlsUrl status }
          }
        }
      ''',
      {
        'input': {'id': id, 'mediaAssetIds': mediaAssetIds},
      },
    );
    return MarketPost.fromJson(result['updatePost'] as Map<String, dynamic>);
  }

  Future<ListingPage> fetchListings({
    ListingFilter filter = const ListingFilter(),
    String? cursor,
    int limit = 20,
  }) async {
    final connection = await getMarketPosts(
      type: filter.type == null ? null : _listingEnum(filter.type!),
      sector: filter.sector == null ? null : _listingEnum(filter.sector!),
      category: filter.category,
      county: filter.county,
      search: filter.search,
      minPrice: filter.minPrice,
      maxPrice: filter.maxPrice,
      first: limit,
      after: cursor,
    );
    return ListingPage(
      items: connection.posts.map((post) => post.toListing()).toList(),
      nextCursor: connection.pageInfo.endCursor,
      hasMore: connection.pageInfo.hasNextPage,
    );
  }

  String _listingEnum(Object value) =>
      value.toString().split('.').last.toUpperCase();

  Future<Map<String, dynamic>> _request(
    String query,
    Map<String, dynamic> variables,
  ) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_accessToken != null) 'Authorization': 'Bearer ${_accessToken!}',
    };

    late http.Response response;
    try {
      response = await _client
          .post(
            endpoint,
            headers: headers,
            body: jsonEncode({'query': query, 'variables': variables}),
          )
          .timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw const ApiException(
        'The request timed out.',
        code: 'TIMEOUT',
        retryable: true,
      );
    } on SocketException {
      throw const ApiException(
        'The network request failed.',
        code: 'NETWORK_ERROR',
        retryable: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'The network request failed.',
        code: 'NETWORK_ERROR',
        retryable: true,
      );
    } on HandshakeException {
      throw const ApiException(
        'The secure connection failed.',
        code: 'NETWORK_ERROR',
      );
    }

    Map<String, dynamic>? body;
    try {
      final decodedBody = jsonDecode(response.body);
      if (decodedBody is Map<String, dynamic>) body = decodedBody;
    } on FormatException {
      if (!_isSuccessfulStatus(response.statusCode)) {
        throw _httpException(response.statusCode);
      }
      throw ApiException(
        'The NeuralBiz server returned an invalid response.',
        code: 'INVALID_RESPONSE',
        statusCode: response.statusCode,
      );
    }

    if (body == null) {
      if (!_isSuccessfulStatus(response.statusCode)) {
        throw _httpException(response.statusCode);
      }
      throw ApiException(
        'The NeuralBiz server returned an invalid response.',
        code: 'INVALID_RESPONSE',
        statusCode: response.statusCode,
      );
    }

    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      final firstError = errors.first;
      final errorMap = firstError is Map<String, dynamic> ? firstError : null;
      final extensions = errorMap?['extensions'];
      final extensionMap = extensions is Map<String, dynamic>
          ? extensions
          : null;
      final statusCode = response.statusCode;
      final code =
          extensionMap?['code']?.toString() ??
          (_isSuccessfulStatus(statusCode)
              ? 'GRAPHQL_ERROR'
              : 'HTTP_$statusCode');
      throw ApiException(
        errorMap?['message']?.toString() ?? 'The GraphQL request failed.',
        code: code,
        statusCode: statusCode,
        retryable: _isRetryableStatus(statusCode),
      );
    }

    if (!_isSuccessfulStatus(response.statusCode)) {
      throw _httpException(
        response.statusCode,
        message: body['message']?.toString(),
        code: body['code']?.toString(),
      );
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(
        'The NeuralBiz server returned no valid GraphQL data.',
        code: 'INVALID_RESPONSE',
        statusCode: response.statusCode,
      );
    }

    return data;
  }

  Future<Map<String, dynamic>> _requestWithRetry(
    String query,
    Map<String, dynamic> variables,
  ) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        return await _request(query, variables);
      } on AppException catch (error) {
        if (!error.retryable || attempt == 2) rethrow;
        await Future<void>.delayed(
          Duration(milliseconds: 500 * (1 << attempt)),
        );
      }
    }
    throw const ApiException('The request could not be completed.');
  }

  Future<void> warmUp() async {
    final pending = _warmUpFuture ??= _checkHealth();
    try {
      await pending;
    } catch (error) {
      if (identical(_warmUpFuture, pending)) _warmUpFuture = null;
      rethrow;
    }
  }

  Future<void> _checkHealth() async {
    late final http.Response response;
    try {
      response = await _client
          .get(endpoint.resolve('/health'))
          .timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw const ApiException(
        'The server health check timed out.',
        code: 'TIMEOUT',
        retryable: true,
      );
    } on SocketException {
      throw const ApiException(
        'The server could not be reached.',
        code: 'NETWORK_ERROR',
        retryable: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'The server could not be reached.',
        code: 'NETWORK_ERROR',
        retryable: true,
      );
    } on HandshakeException {
      throw const ApiException(
        'The secure connection failed.',
        code: 'NETWORK_ERROR',
      );
    }
    if (!_isSuccessfulStatus(response.statusCode)) {
      throw _httpException(response.statusCode);
    }
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic> && body['status'] == 'ok') return;
    } on FormatException {
      // The response below reports a consistent health-check error.
    }
    throw ApiException(
      'The server health check returned an unexpected response.',
      code: 'INVALID_HEALTH_RESPONSE',
      statusCode: response.statusCode,
    );
  }

  bool _isSuccessfulStatus(int statusCode) =>
      statusCode >= 200 && statusCode < 300;

  bool _isRetryableStatus(int statusCode) =>
      statusCode == 502 || statusCode == 503 || statusCode == 504;

  ApiException _httpException(int statusCode, {String? message, String? code}) {
    final retryable = _isRetryableStatus(statusCode);
    return ApiException(
      message ?? 'The server returned HTTP $statusCode.',
      code: code ?? 'HTTP_$statusCode',
      statusCode: statusCode,
      retryable: retryable,
    );
  }
}
