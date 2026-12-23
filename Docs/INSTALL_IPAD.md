# Install Ayah on your iPad (local development build)

Requires an iPad running iPadOS 17 or later, a Mac with Xcode and your Apple Account. Download the same universal source and build local data following the Mac instructions. Connect your iPad to your Mac and select it as Xcode's run destination. In Signing & Capabilities choose the same Personal Team for both the Ayah and AyahWidget targets. For a free account or bundle-ID conflict, use your own unique app bundle ID and matching widget sub-ID. Follow Xcode's Developer Mode prompts on the iPad and run. Add the Home Screen widget using the ordinary iPad widget editor.

The iPad device and simulator SDK targets compiled, but a physical iPad and simulator runtime were not available for UI testing. There is no signed downloadable IPA or App Store link yet. Public iPad distribution uses Apple's appropriate signed distribution route; a raw unsigned IPA is not a general installable app.
