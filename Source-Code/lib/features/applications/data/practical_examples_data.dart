import 'package:material_ui/material_ui.dart';

/// Real-world licensing scenario demonstrating requirements and correct TASL attribution.
class PracticalMediaExample {
  const PracticalMediaExample({
    required this.id,
    required this.mediaType,
    required this.icon,
    required this.licenseCode,
    required this.licenseSlug,
    required this.scenarioTitle,
    required this.scenarioDescription,
    required this.licenseRequirements,
    required this.correctAttribution,
    required this.incorrectAttribution,
    required this.placementTip,
  });

  final String id;
  final String mediaType;
  final IconData icon;
  final String licenseCode;
  final String licenseSlug;
  final String scenarioTitle;
  final String scenarioDescription;
  final List<String> licenseRequirements;
  final String correctAttribution;
  final String incorrectAttribution;
  final String placementTip;
}

/// Seven practical examples covering Photographs, Videos, Music,
/// Educational Resources, Research Papers, Social Media, and Digital Artwork.
abstract final class PracticalExamplesData {
  static const List<PracticalMediaExample> examples = <PracticalMediaExample>[
    PracticalMediaExample(
      id: 'ex_photographs',
      mediaType: 'Photographs',
      icon: Icons.photo_camera_rounded,
      licenseCode: 'CC BY 4.0',
      licenseSlug: 'cc-by',
      scenarioTitle: 'Using a Cityscape Photo in a Commercial Blog Post',
      scenarioDescription:
          'A travel startup finds a high-resolution skyline photo licensed under CC BY 4.0 and crops it to fit a blog header on its monetized website.',
      licenseRequirements: <String>[
        'Commercial use and cropping (adaptation) are permitted under CC BY 4.0.',
        'Must credit Title, Author, Source URL, and License link (TASL).',
        'Must explicitly note that the photo was cropped from the original.',
      ],
      correctAttribution:
          '"Sunset Over Marina Bay" by R. Menon (https://photos.example/marina) is licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Cropped to 16:9 header.',
      incorrectAttribution:
          'Photo via Internet / Credit to original photographer (missing title, author, source, license, and edit note).',
      placementTip:
          'Place directly beneath the image caption or in the article photo-credits footer.',
    ),
    PracticalMediaExample(
      id: 'ex_videos',
      mediaType: 'Videos',
      icon: Icons.videocam_rounded,
      licenseCode: 'CC BY-SA 4.0',
      licenseSlug: 'cc-by-sa',
      scenarioTitle: 'Incorporating Open Footage in an Educational Video',
      scenarioDescription:
          'A filmmaker edits 20 seconds of CC BY-SA 4.0 drone footage into a documentary explainer uploaded to YouTube.',
      licenseRequirements: <String>[
        'Because the footage is adapted into a new video, ShareAlike (SA) applies.',
        'The resulting documentary must also be released under CC BY-SA 4.0.',
        'Include full TASL credit plus a clear note describing how the clip was trimmed.',
      ],
      correctAttribution:
          'Includes footage from "Coastal Wind Farm Aerial" by K. Patel (https://video.example/windfarm), licensed under CC BY-SA 4.0. Trimmed and color-graded. This video is licensed under CC BY-SA 4.0.',
      incorrectAttribution:
          'Drone clip used under Creative Commons (missing ShareAlike license notice and creator details).',
      placementTip:
          'Include in both the video end-credits slate and the public video description box.',
    ),
    PracticalMediaExample(
      id: 'ex_music',
      mediaType: 'Music',
      icon: Icons.music_note_rounded,
      licenseCode: 'CC BY-NC 4.0',
      licenseSlug: 'cc-by-nc',
      scenarioTitle: 'Adding Background Music to a Non-Profit Podcast',
      scenarioDescription:
          'A student community club uses a CC BY-NC 4.0 instrumental track as intro music for a free, ad-free legal awareness podcast.',
      licenseRequirements: <String>[
        'Must remain strictly non-commercial (no sponsorships, paid ads, or paywalls).',
        'Trimming the track to a 15-second intro is an adaptation—note the edit.',
        'Credit the composer, track title, source platform, and CC BY-NC 4.0 license.',
      ],
      correctAttribution:
          'Intro music: "Morning Acoustic Loop" by A. Verma (https://audio.example/morning-loop), licensed under CC BY-NC 4.0. Faded and trimmed to 15 seconds.',
      incorrectAttribution:
          'Background music from Free Music Archive (omits artist, track title, and NC license link).',
      placementTip:
          'Mention briefly in the audio outro and paste the full linked TASL text in episode show notes.',
    ),
    PracticalMediaExample(
      id: 'ex_educational',
      mediaType: 'Educational Resources',
      icon: Icons.menu_book_rounded,
      licenseCode: 'CC BY-SA 4.0',
      licenseSlug: 'cc-by-sa',
      scenarioTitle: 'Translating Open Course Slides for Regional Students',
      scenarioDescription:
          'A college instructor downloads an open-licensed licensing textbook chapter (CC BY-SA 4.0), translates it into Tamil, and adds local case studies.',
      licenseRequirements: <String>[
        'Translations and added case studies are adaptations allowed under CC BY-SA 4.0.',
        'The translated slide deck must be shared under CC BY-SA 4.0 as well.',
        'State clearly that the work is a Tamil translation with added case studies.',
      ],
      correctAttribution:
          'Adapted and translated into Tamil from "Open IP Foundations" by Global OER Lab (https://oer.example/ip-foundations), CC BY-SA 4.0. This adaptation is shared under CC BY-SA 4.0.',
      incorrectAttribution:
          'Slides prepared from open online notes (fails to credit source or apply ShareAlike).',
      placementTip:
          'Display on the title/copyright slide and footer of downloadable PDF handouts.',
    ),
    PracticalMediaExample(
      id: 'ex_research',
      mediaType: 'Research Papers',
      icon: Icons.science_rounded,
      licenseCode: 'CC BY 4.0',
      licenseSlug: 'cc-by',
      scenarioTitle: 'Reproducing a Chart from an Open-Access Journal Paper',
      scenarioDescription:
          'A researcher includes a comparative data chart from a peer-reviewed CC BY 4.0 journal article inside a new conference paper.',
      licenseRequirements: <String>[
        'No separate publisher fee or written permission is needed under CC BY 4.0.',
        'Cite the paper title, authors, DOI/URL, and explicitly state CC BY 4.0.',
        'If axis labels or colors were re-styled, note "Adapted from" in the figure caption.',
      ],
      correctAttribution:
          'Figure 2 adapted from "Global Open Licensing Trends (2025)" by S. Rao & M. Chen, DOI: 10.1234/lic.2025.09, licensed under CC BY 4.0. Axis formatting simplified.',
      incorrectAttribution:
          'Source: Rao et al., 2025 (academic citation alone omits the CC BY 4.0 license link and adaptation notice).',
      placementTip:
          'Put directly inside the figure caption AND include the full citation in References.',
    ),
    PracticalMediaExample(
      id: 'ex_social_media',
      mediaType: 'Social Media',
      icon: Icons.share_rounded,
      licenseCode: 'CC BY-NC-ND 4.0',
      licenseSlug: 'cc-by-nc-nd',
      scenarioTitle: 'Reposting a Legal Awareness Infographic on LinkedIn',
      scenarioDescription:
          'An NGO reposts a creator’s CC BY-NC-ND 4.0 "Know Your Rights" infographic on its non-commercial community social media page.',
      licenseRequirements: <String>[
        'NoDerivatives (ND): Do NOT crop out the footer, add your logo, or edit text.',
        'NonCommercial (NC): Do NOT boost it as a paid commercial ad.',
        'Include compact TASL attribution directly in the post caption.',
      ],
      correctAttribution:
          'Infographic: "Digital Copyright Quick Guide" by Civic Design Studio (https://civic.example/guide) • CC BY-NC-ND 4.0 (shared unmodified).',
      incorrectAttribution:
          'Reposted! DM for credit / removed bottom watermark (violates ND and attribution rules).',
      placementTip:
          'Place in the top caption lines (not buried in comments) and keep image unedited.',
    ),
    PracticalMediaExample(
      id: 'ex_digital_artwork',
      mediaType: 'Digital Artwork',
      icon: Icons.brush_rounded,
      licenseCode: 'CC BY-ND 4.0',
      licenseSlug: 'cc-by-nd',
      scenarioTitle: 'Displaying Digital Illustration on a Conference Website',
      scenarioDescription:
          'A tech conference displays an illustrator’s CC BY-ND 4.0 digital poster verbatim on its commercial event landing page.',
      licenseRequirements: <String>[
        'Commercial display is allowed under CC BY-ND 4.0 ONLY if artwork is completely unchanged.',
        'Do NOT overlay event dates, recolor layers, or animate parts of the artwork.',
        'Credit the artist, artwork title, portfolio URL, and CC BY-ND 4.0 license.',
      ],
      correctAttribution:
          'Artwork: "Justice in Digital Space" by N. Kapoor (https://art.example/justice-digital), licensed under CC BY-ND 4.0. Displayed unmodified.',
      incorrectAttribution:
          'Artwork edited with conference banner overlay (violates NoDerivatives restriction).',
      placementTip:
          'Place immediately below the artwork card or in the visible Credits section of the page.',
    ),
  ];
}
