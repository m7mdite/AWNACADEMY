class CourseModel {
  String? sId;
  String? courseName;
  String? createdAt;
  String? updatedAt;
  int? iV;
  @override
  String toString() {
    return courseName ?? "اسم الكورس غير متوفر";
  }
  CourseModel(
      {this.sId,
      this.courseName,
      this.createdAt,
      this.updatedAt,
      this.iV});

  CourseModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    courseName = json['course_name'];
    
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['course_name'] = courseName;
   
    // data['created_at'] = createdAt;
    // data['updated_at'] = updatedAt;
    // data['__v'] = iV;
    return data;
  }
}
