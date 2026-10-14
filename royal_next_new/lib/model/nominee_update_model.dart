class NomineeUpdateData {
  const NomineeUpdateData({
    required this.name,
    required this.mobile,
    required this.relationship,
    required this.percentage,
    required this.imagePath,
    required this.nidFrontPath,
    required this.nidBackPath,
    required this.signaturePath,
  });

  final String name;
  final String mobile;
  final String relationship;
  final int percentage;
  final String imagePath;
  final String nidFrontPath;
  final String nidBackPath;
  final String signaturePath;
}
