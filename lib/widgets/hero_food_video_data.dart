class DropBuildDish {
  const DropBuildDish({
    required this.id,
    required this.tabLabel,
    required this.title,
    required this.subtitle,
    required this.startStillUrl,
    required this.buildVideoUrl,
    required this.endPlateUrl,
    required this.endPlateAlt,
    required this.revealSeconds,
    required this.objectPosition,
  });

  final String id;
  final String tabLabel;
  final String title;
  final String subtitle;
  final String startStillUrl;
  final String buildVideoUrl;
  final String endPlateUrl;
  final String endPlateAlt;
  final double revealSeconds;
  final String objectPosition;
}

const dropBuildDishes = <DropBuildDish>[
  DropBuildDish(
    id: 'bibimbap',
    tabLabel: 'BIBIMBAP',
    title: 'The Stone Bowl',
    subtitle: 'Sizzling rice. Bulgogi beef. Gochujang.',
    startStillUrl:
        'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184622_013f0a17-3d41-49a1-882a-6078dee5193c.png&w=1920&q=85',
    buildVideoUrl:
        'https://d8j0ntlcm91z4.cloudfront.net/user_38xzZboKViGWJOttwIXH07lWA1P/hf_20261212_184711_d059fa76-242b-4d56-897a-73776729d4f7.mp4',
    endPlateUrl:
        'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184531_4c1d66bb-d81d-4b3f-a4df-5b0837613dc9.png&w=1920&q=85',
    endPlateAlt: 'Stone pot bibimbap',
    revealSeconds: 2.0,
    objectPosition: '62% 50%',
  ),
  DropBuildDish(
    id: 'dumplings',
    tabLabel: 'DUMPLINGS',
    title: 'The Steamer',
    subtitle: 'Pork and chive. Chili soy. Twelve pieces.',
    startStillUrl:
        'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184624_3c9880c6-a7ed-4338-865e-1dee58fff0a8.png&w=1920&q=85',
    buildVideoUrl:
        'https://d8j0ntlcm91z4.cloudfront.net/user_38xzZboKViGWJOttwIXH07lWA1P/hf_20261212_184714_1d925bed-7735-4b54-88fb-7e8dd1e6fd54.mp4',
    endPlateUrl:
        'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184537_8af92c4e-97aa-4845-a6ca-0ce8ff63b28f.png&w=1920&q=85',
    endPlateAlt: 'Steamed dumplings',
    revealSeconds: 2.2,
    objectPosition: '60% 50%',
  ),
  DropBuildDish(
    id: 'chicken',
    tabLabel: 'CHICKEN',
    title: 'The Crunch Bucket',
    subtitle: 'Double fried. Sticky glaze. Sesame.',
    startStillUrl:
        'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184626_0ba33727-a4ae-48c6-956b-b7b21f6a337d.png&w=1920&q=85',
    buildVideoUrl:
        'https://d8j0ntlcm91z4.cloudfront.net/user_38xzZboKViGWJOttwIXH07lWA1P/hf_20261212_184718_b4dc50b9-9931-46a3-929a-765435f3cb91.mp4',
    endPlateUrl:
        'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20261212_184544_ef140212-c090-4256-a78a-b814a7214469.png&w=1920&q=85',
    endPlateAlt: 'Korean fried chicken',
    revealSeconds: 1.9,
    objectPosition: '62% 50%',
  ),
];
