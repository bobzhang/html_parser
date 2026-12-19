///|
/// How sanitizer handles elements whose tag names are not allowlisted.
#derive(Debug, Eq)
pub(all) enum DisallowedTagHandling {
  Unwrap
  Escape
  Drop
}

///|
/// How sanitizer reports unsafe input that it strips or rewrites.
#derive(Debug, Eq)
pub(all) enum UnsafeHandling {
  Strip
  Raise
  Collect
}

///|
/// Action used after a URL value passes the configured URL checks.
#derive(Debug, Eq)
pub(all) enum UrlHandling {
  UrlAllow
  UrlStrip
  UrlProxy
}

///|
/// Callback wrapper used to rewrite or reject URL values before validation.
///
/// The callback receives normalized tag name, normalized attribute name, and the
/// raw attribute value. Returning `None` drops the URL.
struct UrlFilter {
  callback : (String, String, String) -> String?
}

///|
pub impl Debug for UrlFilter with fn to_repr(_) {
  Repr::opaque_("UrlFilter", Repr::unit())
}

///|
/// Proxy endpoint used when a URL rule selects `UrlProxy`.
///
/// Sanitized URLs are emitted as `url?param=<encoded-url>` or
/// `url&param=<encoded-url>` depending on whether the proxy URL already has a
/// query string.
#derive(Debug)
struct UrlProxy {
  url : String
  param : String
}

///|
/// Per-attribute URL validation rule.
///
/// Rules can restrict schemes and hosts, disallow fragments, normalize
/// protocol-relative URLs, override relative-URL handling, or route accepted
/// URLs through a proxy.
#derive(Debug)
struct UrlRule {
  allow_fragment : Bool
  resolve_protocol_relative : String?
  allowed_schemes : Set[String]
  allowed_hosts : Set[String]
  handling : UrlHandling?
  allow_relative : Bool?
  proxy : UrlProxy?
}

///|
/// URL rule bound to a tag and attribute name.
#derive(Debug)
struct UrlPolicyRule {
  tag : String
  attr : String
  rule : UrlRule
}

///|
/// URL sanitization policy shared by URL-bearing attributes.
///
/// Exact `(tag, attr)` rules take precedence. Unmatched URL-like attributes use
/// the default handling and relative-URL behavior.
#derive(Debug)
struct UrlPolicy {
  default_handling : UrlHandling
  default_allow_relative : Bool
  allow_rules : Map[String, UrlRule]
  proxy : UrlProxy?
  url_filter : UrlFilter?
}

///|
/// DOM sanitization policy.
///
/// A policy controls allowed tags and attributes, URL filtering, comment and
/// doctype handling, foreign-content hardening, CSS style allowlists, selector
/// limits used by transform hooks, and unsafe-input reporting.
#derive(Debug)
struct SanitizationPolicy {
  allowed_tags : Set[String]
  allowed_attributes : Map[String, Set[String]]
  url_policy : UrlPolicy
  drop_comments : Bool
  drop_doctype : Bool
  drop_foreign_namespaces : Bool
  drop_content_tags : Set[String]
  disallowed_tag_handling : DisallowedTagHandling
  force_link_rel : Array[String]
  allowed_css_properties : Set[String]
  strip_invisible_unicode : Bool
  selector_limits : @sel.SelectorLimits
  unsafe_handling : UnsafeHandling
  security_errors : Array[@core.ParseError]
}
