import 'package:json2dart_safe/json2dart.dart';

class SysSiteDomainManagerModel {
  String? id;
  String? domain;
  String? line;
  bool? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  SysSiteDomainManagerModel({
    this.id,
    this.domain,
    this.line,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('id', this.id)
      ..put('domain', this.domain)
      ..put('line', this.line)
      ..put('status', this.status)
      ..put('createdAt', this.createdAt?.toIso8601String())
      ..put('updatedAt', this.updatedAt?.toIso8601String());
  }

  SysSiteDomainManagerModel.fromJson(Map<String, dynamic> json) {
    this.id = json.asString('id');
    this.domain = json.asString('domain');
    this.line = json.asString('line');
    this.status = json.asBool('status');
    this.createdAt = json.asString('createdAt') != null
        ? DateTime.tryParse(json.asString('createdAt')!)
        : null;
    this.updatedAt = json.asString('updatedAt') != null
        ? DateTime.tryParse(json.asString('updatedAt')!)
        : null;
  }

  static SysSiteDomainManagerModel toBean(Map<String, dynamic> json) =>
      SysSiteDomainManagerModel.fromJson(json);
}
