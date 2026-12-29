# Put a domain up for sale with a DNS record

How to mark a domain name as for sale with a `_for-sale` TXT record, as described in [RFC 10023](https://www.rfc-editor.org/info/rfc10023) (July 2026). With copy-paste examples, common mistakes and a small script to check your records.

The record tells people and tools that a registered domain can be bought, at what price, and how to reach the owner. You add it in your own DNS. No marketplace or account is needed.

## Quick start

Add these TXT records to the DNS of `example.com`:

```dns
_for-sale.example.com.  3600  IN  TXT  "v=FORSALE1;fval=EUR1000"
_for-sale.example.com.  3600  IN  TXT  "v=FORSALE1;furi=mailto:owner@example.com"
```

Most DNS panels ask for three fields:

| Type | Name | Value |
|---|---|---|
| TXT | `_for-sale` | `v=FORSALE1;fval=EUR1000` |
| TXT | `_for-sale` | `v=FORSALE1;furi=mailto:owner@example.com` |

Then check the result:

```sh
dig +short TXT _for-sale.example.com
```

No longer for sale? Remove the records.

## What you can put in a record

Every record starts with `v=FORSALE1;`, followed by at most one of these tags:

| Tag | Meaning | Example |
|---|---|---|
| `fval=` | Asking price: currency in capitals, then the amount | `v=FORSALE1;fval=USD2500` |
| `furi=` | One link to contact you or read more: `https`, `http`, `mailto` or `tel` | `v=FORSALE1;furi=https://example.com/buy` |
| `ftxt=` | Short text for people | `v=FORSALE1;ftxt=Logo included` |
| `fcod=` | A code that only has meaning for a party that knows it, such as a registry | `v=FORSALE1;fcod=EXCO-S2lscm95` |

Only `v=FORSALE1;` is also valid. It means: for sale, no details.

## Common mistakes

| Wrong | Right | Why |
|---|---|---|
| `v=FORSALE1;fval=EUR1000;furi=mailto:…` | Two separate records | One tag per record |
| `v=forsale1;fval=EUR1000` | `v=FORSALE1;fval=EUR1000` | The version tag is case-sensitive |
| `v=FORSALE1;fval=EUR 1000` | `v=FORSALE1;fval=EUR1000` | No space between currency and amount |
| `v=FORSALE1;fval=eur1.000,00` | `v=FORSALE1;fval=EUR1000.00` | Capitals, a decimal point, no thousands separator |
| `v=FORSALE1;furi=owner@example.com` | `v=FORSALE1;furi=mailto:owner@example.com` | It has to be a full URI |
| `"v=FORSALE1;" "fval=EUR1000"` | `"v=FORSALE1;fval=EUR1000"` | One string per record, at most 255 bytes |
| Name `_forsale` or `for-sale` | Name `_for-sale` | Underscore and hyphen are both required |

## Check a domain

[`check-for-sale.sh`](check-for-sale.sh) reads the records and points out mistakes. It needs `bash` and `dig`.

```console
$ ./check-for-sale.sh example.com
OK    price    EUR1000
OK    contact  mailto:owner@example.com
=> example.com is marked as for sale
```

The exit code is 0 when the domain is marked as for sale, 1 when it is not and 2 when the lookup failed.

## Good to know

- **Your contact details are public.** Anyone can read them in the DNS, including spammers. Use an address you can spare.
- **The price is not binding.** The RFC describes it as indicative. The deal itself happens between buyer and seller.
- **Keep the TTL at one hour or less**, so a sold domain does not stay listed for long.
- **Building a tool that reads these records?** Treat the content as untrusted: validate and escape it, and never redirect visitors to a `furi` link without asking them first.

## Show visitors a for-sale page

The records are invisible to someone who types the domain into a browser. You can host a page yourself, or use [sellviaDNS](https://sellviadns.com/?ref=github), a free service that turns the records into a page. For that you point the domain to its server:

| Type | Name | Value |
|---|---|---|
| A | `@` | `91.99.148.64` |
| AAAA (optional, for IPv6) | `@` | `2a01:4f8:c014:d22c::1` |

Remove `A`, `AAAA` and `CNAME` records on `@` that point elsewhere. This replaces the website that is on the domain now. sellviaDNS accepts only `mailto:` as contact, to prevent phishing.

## About

Maintained by the makers of sellviaDNS. This is not an official IETF page: when in doubt, [the RFC](https://www.rfc-editor.org/rfc/rfc10023.html) is right. Found a mistake? Open an issue.
