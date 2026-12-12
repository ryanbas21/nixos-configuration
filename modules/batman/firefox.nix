{
  users.batman.home.base = { ... }: {
    programs.firefox = {
      enable = true;

      # Enterprise policies (program-level, applies to all profiles)
      policies = {
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableFirefoxAccounts = false; # flip to true if you don't use Sync
        DontCheckDefaultBrowser = true;
        OfferToSaveLogins = false; # using 1Password instead
        # disable  built in stores
        PasswordManagerEnabled = false;
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        FirefoxSuggest = {
          WebSuggestions = false;
          SponsoredSuggestions = false;
          ImproveSuggest = false;
          Locked = true;
        };
        EnableTrackingProtection = {
          Value = true;
          Locked = true;
          Cryptomining = true;
          Fingerprinting = true;
          EmailTracking = true;
        };
        HttpsOnlyMode = "force_enabled";
        # Cookies.Behavior = "reject-foreign"; # ETP's Total Cookie Protection is already decent

        ExtensionSettings = {
          "uBlock0@raymondhill.net" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
            private_browsing = true;
          };
          # 1Password
          "{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/1password-x-password-manager/latest.xpi";
          };
          # Multi-Account Containers
          "@testpilot-containers" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/multi-account-containers/latest.xpi";
          };
        };

        "3rdparty".Extensions."uBlock0@raymondhill.net".adminSettings =
          builtins.readFile ../../ublock-backup.txt;
      };

      profiles.default = {
        containersForce = true;
        containers = {
          google = { id = 1; color = "blue"; icon = "fingerprint"; };
          shopping = { id = 3; color = "orange"; icon = "cart"; };
        };
        isDefault = true;

        # Search
        search = {
          force = true;

          default = "ddg";
          privateDefault = "ddg";

          engines = {
            ddg = {
              name = "DuckDuckGo";
              urls = [{
                template = "https://duckduckgo.com/?q={searchTerms}";
              }];
              definedAliases = [ "@ddg" ];
            };

            nix-packages = {
              name = "Nix Packages";
              urls = [{
                template = "https://search.nixos.org/packages";
                params = [
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }];
              definedAliases = [ "@np" ];
            };

            nix-options = {
              name = "NixOS Options";
              urls = [{
                template = "https://search.nixos.org/options";
                params = [
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }];
              definedAliases = [ "@no" ];
            };

            nix-wiki = {
              name = "NixOS Wiki";
              urls = [{
                template = "https://wiki.nixos.org/w/index.php";
                params = [
                  {
                    name = "search";
                    value = "{searchTerms}";
                  }
                ];
              }];
              definedAliases = [ "@nw" ];
            };
          };

          order = [
            "ddg"
            "nix-packages"
            "nix-options"
            "nix-wiki"
          ];
        };

        # General Firefox preferences
        settings = {
          "browser.startup.homepage" = "https://duckduckgo.com/";

          "browser.newtabpage.enabled" = true;

          # Don't ask every time where downloads go
          "browser.download.useDownloadDir" = true;

          # A little more privacy
          "privacy.trackingprotection.enabled" = true;

          # Smooth scrolling
          "general.smoothScroll" = true;

          # Fingerprinting: FPP is the targeted, low-breakage version of RFP
          "privacy.fingerprintingProtection" = true;
          # (privacy.resistFingerprinting = true is the heavy option: UTC timezone, letterboxing, lots of breakage)

          # Tracking / referrers / GPC
          "privacy.globalprivacycontrol.enabled" = true;
          "network.http.referer.XOriginTrimmingPolicy" = 2; # send only origin cross-site

          # Stop speculative connections
          "network.prefetch-next" = false;
          "network.dns.disablePrefetch" = true;
          "network.predictor.enabled" = false;
          "network.http.speculative-parallel-limit" = 0;

          # WebRTC: don't leak local interface IPs (calls still work)
          "media.peerconnection.ice.default_address_only" = true;

          # New tab / URL bar noise
          "browser.newtabpage.activity-stream.showSponsored" = false;
          "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
          "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
          "browser.urlbar.suggest.quicksuggest.sponsored" = false;
          "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;

          # Telemetry belt-and-suspenders (policy covers most of it)
          "datareporting.healthreport.uploadEnabled" = false;
          "browser.ping-centre.telemetry" = false;

          # UI: required for userChrome.css to load
          "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        };

        # Make Firefox's UI a little cleaner
        userChrome = ''
          /* Hide the tab bar when there's only one tab */
          #tabbrowser-tabs .tabbrowser-tab:only-of-type {
            display: none !important;
          }

          /* Make the toolbar slightly more compact */
          :root {
            --toolbar-field-border-radius: 12px !important;
          }

          #urlbar {
            border-radius: 12px !important;
          }
        '';
      };
    };
  };
}
