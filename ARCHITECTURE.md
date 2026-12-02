# Media storage and playback

Authenticated media uploads use `POST /media/upload` with multipart fields
`kind` and `file`. Uploads are streamed to a temporary file and limited to
5 MiB for images and 100 MiB for videos. Supported formats are JPG, JPEG, PNG,
WebP, MP4, and MOV.

The upload response contains `assetId`, `url`, `kind`, `mimeType`, and `size`.
Video playback uses the uploaded video URL directly; HLS transcoding and
pre-signed playback URLs are not used.

Storage defaults to Cloudinary when all three Cloudinary environment variables
are present; otherwise it uses local storage. Production local storage requires
a configured public `PUBLIC_BASE_URL`.
