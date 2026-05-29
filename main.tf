# ACM Certificate (validated via DNS)
resource "aws_acm_certificate" "cert" {
  provider          = aws.us_east_1
  domain_name       = var.domain_name
  validation_method = "DNS"

  subject_alternative_names = ["www.${var.domain_name}"]

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(var.tags, {
    Name        = "${var.domain_name}-cert"
    Environment = var.environment
  })
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "main" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = "CloudFront for ${var.domain_name} - Digital Ocean Origin"
  price_class     = "PriceClass_All"
  http_version    = "http2and3"
  web_acl_id      = null

  # Origin (Digital Ocean)
  origin {
    domain_name = var.origin_domain
    origin_id   = "digitalocean-origin"

    custom_origin_config {
      http_port                = 80
      https_port               = 443
      origin_protocol_policy   = "https-only" # Recommended
      origin_ssl_protocols     = ["TLSv1.2"]
      origin_keepalive_timeout = 60
      origin_read_timeout      = 60
    }

  }

  # Default Cache Behavior (WordPress optimized)
  default_cache_behavior {
    allowed_methods = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods  = ["GET", "HEAD", "OPTIONS"]

    target_origin_id = "digitalocean-origin"

    cache_policy_id          = "658327ea-f89d-4fab-a63d-7e88639e58f6" # CachingOptimized
    origin_request_policy_id = "b689b0a8-53d0-11e8-9c2d-529269fb1459" # AllViewer (or AllViewerExceptHostHeader)

    compress = true

    viewer_protocol_policy = "redirect-to-https"

    # Forward necessary items for WordPress
    forwarded_values {
      query_string = true
      headers      = ["Host", "CloudFront-Forwarded-Proto", "Origin", "Access-Control-Request-Method", "Access-Control-Request-Headers"]
      cookies {
        forward = "all"
      }
    }
  }

  # Bypass cache for admin and login pages
  ordered_cache_behavior {
    path_pattern     = "/wp-admin/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "digitalocean-origin"

    cache_policy_id          = "4135ea2d-6df8-44a3-9df3-4e5a0e6f2c6e" # CachingDisabled
    origin_request_policy_id = "b689b0a8-53d0-11e8-9c2d-529269fb1459"

    viewer_protocol_policy = "redirect-to-https"
  }

  ordered_cache_behavior {
    path_pattern     = "/wp-login.php"
    allowed_methods  = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "digitalocean-origin"

    cache_policy_id          = "4135ea2d-6df8-44a3-9df3-4e5a0e6f2c6e" # CachingDisabled
    origin_request_policy_id = "b689b0a8-53d0-11e8-9c2d-529269fb1459"

    viewer_protocol_policy = "redirect-to-https"
  }

  # Static assets
  ordered_cache_behavior {
    path_pattern     = "/wp-content/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "digitalocean-origin"

    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" # CachingOptimized
    compress        = true

    viewer_protocol_policy = "redirect-to-https"
  }

  aliases = [var.domain_name, "www.${var.domain_name}"]

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.cert.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  tags = merge(var.tags, {
    Name        = "${var.domain_name}-cloudfront"
    Environment = var.environment
  })
}
