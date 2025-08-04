/*
 * @Author: wangdazhuang
 * @Date: 2025-02-19 19:31:35
 * @LastEditTime: 2025-03-15 10:03:26
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/utils/enum.dart
 */
// ignore_for_file: constant_identifier_names

import 'dart:async';

import 'package:ai_yi_fan_app/assets/assets.dart';

typedef ValueCallback<T> = void Function(T);
typedef FutureOrValueCallback<T, F> = FutureOr<F> Function(T);
typedef FutureOrValueCallback2<T, T1, F> = FutureOr<F> Function(T, T1);
typedef FutureOrPredicate = FutureOr<bool?> Function();

// 视频排序
typedef VideoSortType = int;

abstract class VideoSortTypeEnum {
  static const VideoSortType none = 0;
  static const VideoSortType latest = 1; // 最近更新
  static const VideoSortType mostPlayed = 2; // 最多观看(播放)
  static const VideoSortType mostFav = 3; // 最多喜欢
}

enum VideoLayout { small, big }

typedef ClassifyVideoType = int;

abstract class CliassifyVideoTypeEnum {
  static const ClassifyVideoType none = 0;
  static const ClassifyVideoType horzontal = 1; // 每行2个(横版)
  static const ClassifyVideoType vertical = 2; // 每行3个(竖版)
}

// 视频的分类类型
typedef ShiPinClassifyType = int;

///0-免费、1-vip、2-付费 3-短视频 4-禁区
abstract class ShiPinClassifyTypeEnum {
  static const ShiPinClassifyType free = 0;
  static const ShiPinClassifyType vip = 1;
  static const ShiPinClassifyType pay = 2;
  static const ShiPinClassifyType short = 3;
  static const ShiPinClassifyType forbidden = 4;
}

enum StationDetailStyle { horizontal, vertical, rank }

// 频道样式
typedef StationType = int;

abstract class StationTypeEnum {
  static const StationType none = 0;
  static const StationType h2WithHead = 1; // 第一个单独占一行，其余每行显示2个
  static const StationType h2 = 2; // 横版4宫格，每行显示2个（两行,4个）
  static const StationType h2_3 = 3; // 横版6宫格，同h2 (三行,6个)
  static const StationType v3 = 4; // 竖版6宫格，每行显示3个
  static const StationType v2 = 5; // 竖版6宫格，每行显示2个
  static const StationType saleRank = 6; // 销售排行
  static const StationType playRank = 7; // 播放排行
  static const StationType favRank = 8; // 收藏排行

  static bool isRank(StationType type) =>
      type == saleRank || type == playRank || type == favRank;

  // 需要显示 查看更多和换一换 的类型
  static bool showMoreAndChange(StationType type) =>
      type == h2WithHead || type == h2 || type == h2_3 || isRank(type);

  // 详情页是否使用横版样式
  static StationDetailStyle getDetailStyle(StationType type) {
    if (type == v3 || type == v2) {
      return StationDetailStyle.vertical;
    } else if (isRank(type)) {
      return StationDetailStyle.rank;
    } else {
      return StationDetailStyle.horizontal;
    }
  }

  //换一换pageSize
  static int pageSize(StationType type) => switch (type) {
        h2WithHead => 5,
        h2 => 4,
        h2_3 => 6,
        v3 => 6,
        v2 => 6,
        saleRank => 4,
        playRank => 4,
        favRank => 4,
        _ => 0,
      };
}

typedef MainTabName = String;

abstract class MainTabNameEnum {
  static const MainTabName home = 'index';
  static const MainTabName video = 'video';
  static const MainTabName forbidden = 'forbidden';
  static const MainTabName community = 'community';
  static const MainTabName mine = 'mine';
}

typedef AiTabName = String;

abstract class AiTabNameEnum {
  static const AiTabName index = 'index';
  static const AiTabName cloth = 'cloth';
  static const AiTabName faceImage = 'faceImage';
  static const AiTabName faceVideo = 'faceVideo';
  static const AiTabName faceCustom = 'faceCustom';
}

typedef PaymentType = String;

abstract class PaymentTypeEnum {
  static const PaymentType none = '';
  static const PaymentType balance = '0001';
  static const PaymentType alipay = '1001';
  static const PaymentType wechat = '1002';
  static const PaymentType unionPay = '1003';

  static bool isBalance(PaymentType payment) => payment == balance;

  static bool isAlipay(PaymentType payment) => payment == alipay;

  static bool isWechat(PaymentType payment) => payment == wechat;

  static bool isUnionPay(PaymentType payment) => payment == unionPay;

  static RechType toRechType(PaymentType payment) => switch (payment) {
        balance => RechTypeEnum.gold,
        alipay => RechTypeEnum.alipay,
        wechat => RechTypeEnum.wechat,
        unionPay => RechTypeEnum.unionPay,
        _ => RechTypeEnum.gold,
      };
}

typedef RechType = int;

abstract class RechTypeEnum {
  static const RechType gold = 0; // 余额
  static const RechType alipay = 1; // 支付宝
  static const RechType wechat = 2; // 微信
  static const RechType unionPay = 3; // 云闪付
}

typedef PurType = int;

abstract class PurTypeEnum {
  static const PurType vip = 2;
  static const PurType gold = 3;
  static const PurType ticket = 4;
  static const PurType aiVip = 5;
  static const PurType groupBuy = 5;
}

typedef AdPlaceEnum = String;

abstract class AdPlaceNameEnum {
  static const AdPlaceEnum START = "START";

  static const AdPlaceEnum INDEXBANNER = "INDEXBANNER";

  ///直播九宫格广告
  static const AdPlaceEnum LIVE_STREAM = "LIVE_STREAM";

  /// 首页Banner位
  static const AdPlaceEnum NDD_BANNER = 'NDD_BANNER';

  /// 推荐banner
  static const AdPlaceEnum HKJ_BANNER = 'HKJ_BANNER';

  /// 我的
  static const AdPlaceEnum MINE = 'MINE';

  /// 视频插入广告
  static const AdPlaceEnum VIDEO_WIDGET = 'VIDEO_WIDGET';

  /// 弹窗广告
  static const AdPlaceEnum BULLET_WIDGET = 'BULLET_WIDGET';

  /// 视频播放
  static const AdPlaceEnum PLAY_WIDGET = 'PLAY_WIDGET';

  /// 小图播放
  static const AdPlaceEnum PLAY_MARK = 'PLAY_MARK';

  /// 视频详情页
  static const AdPlaceEnum VIDEO_DETAIL = 'VIDEO_DETAIL';

  /// 搜索页
  static const AdPlaceEnum SEARCH = 'SEARCH';

  /// 通用横板插入
  static const AdPlaceEnum HORIZONTAL_INSERT = 'HORIZONTAL_INSERT';

  /// 社区文字
  static const AdPlaceEnum COMMUNITY_WORD_INSERT = 'COMMUNITY_WORD_INSERT';

  /// 播放页下载
  static const AdPlaceEnum PLAY_DOWNLOAD = 'PLAY_DOWNLOAD';

  /// 悬浮广告
  static const AdPlaceEnum CORNER_LEVITATE = 'CORNER_LEVITATE';

  /// 底部广告
  static const AdPlaceEnum BOTTOM_BANNER = 'BOTTOM_BANNER';

  /// 底部广告 (新)
  static const AdPlaceEnum BOTTOM_BANNER_APP = 'BOTTOM_BANNER_APP';

  /// 暂停广告 (新)
  static const AdPlaceEnum VIDEO_PAUSED = 'VIDEO_PAUSED';

  /// 短视频-底部文字
  static const AdPlaceEnum SV_BOTTOM_BANNER_APP = 'SV_BOTTOM_BANNER_APP';

  /// 短视频-右侧
  static const AdPlaceEnum SV_BRUSH_RIGHT_LEVITATE = 'SV_BRUSH_RIGHT_LEVITATE';

  /// 短视频-顶部
  static const AdPlaceEnum SV_PLAY_UN_VIP = 'SV_PLAY_UN_VIP';
}

typedef VideoTypeEnum = int;

///视频类型：0-普通视频 1-VIP视频 2-付费视频
abstract class VideoTypeValueEnum {
  // ignore: constant_identifier_names
  static const VideoTypeEnum Commmon = 0;

  // ignore: constant_identifier_names
  static const VideoTypeEnum VIP = 1;

  // ignore: constant_identifier_names
  static const VideoTypeEnum Pay = 2;
}

///不能关于原因 1-无次数 2-需要付费 3-需要vip 4-无粉丝团门票
typedef VideoReasonTypeEnum = int;

abstract class VideoReasonTypeValueEnum {
  // ignore: constant_identifier_names
  static const VideoReasonTypeEnum HaveNoTimes = 1;

  // ignore: constant_identifier_names
  static const VideoReasonTypeEnum NeedPay = 2;

  // ignore: constant_identifier_names
  static const VideoReasonTypeEnum VIP = 3;
// ignore: constant_identifier_names
  static const VideoReasonTypeEnum Luoli = 4;
}

///关联视频描述类型: 1-点击观看原片 2-点击观看解说版
typedef RSVideoDescType = int;

abstract class RSVideoDescTypeValueEnum {
  // ignore: constant_identifier_names
  static const RSVideoDescType original = 1;

  // ignore: constant_identifier_names
  static const RSVideoDescType speak = 2;
}

// 博主性别
typedef UserGenderType = int;

abstract class UserGenderTypeEnum {
  static const UserGenderType none = 0;
  static const UserGenderType female = 1; // 女
  static const UserGenderType male = 2; // 男
  static const UserGenderType third = 3; // 中性
}

// 视频Mark
typedef VideoMarkType = int;

abstract class VideoMarkTypeEnum {
  static const VideoMarkType none = 0;
  static const VideoMarkType long = 1; // 长视频
  static const VideoMarkType short = 2; // 短视频
}

typedef UserUpType = int;

///博主类型 1普通up 2-明星 3-出品方
abstract class UserUpTypeEnum {
  static const UserUpType common = 1;
  static const UserUpType star = 2;
  static const UserUpType producer = 3;
}

typedef VipType = int;

/// VIP 类型
abstract class VipTypeEnum {
  static const VipType none = 0;

  static const VipType forbiddenMonth = 7; // 禁区月卡
  static const VipType forbiddenYear = 8; // 禁区年卡
}

/// AI绘画tab页样式
typedef AiDrawPromptShowType = int;

abstract class AiDrawPromptShowTypeEnum {
  static const AiDrawPromptShowType none = 0;
  static const AiDrawPromptShowType text = 1; // warp text
  static const AiDrawPromptShowType image = 2; // 一排三个图片
}

// AI 脱衣类型
typedef AiClothType = int;

abstract class AiClothTypeEnum {
  static const AiClothType none = 0;
  static const AiClothType shangYi = 1; // 掀起上衣
  static const AiClothType biJiNi = 2; // 比基尼
  static const AiClothType shaQun = 3; // 透明纱裙
  static const AiClothType qiPao = 4; // 透明旗袍
}

// AI 换脸
typedef AiFaceClassifyType = int;

abstract class AiFaceClassifyTypeEnum {
  static const AiFaceClassifyType none = 0;
  static const AiFaceClassifyType image = 1; // 图片
  static const AiFaceClassifyType video = 2; // 视频
}

// AI 申诉状态
typedef AiAppealType = int;

abstract class AiAppealTypeEnum {
  static const AiAppealType none = 0; //未申诉
  static const AiAppealType appeal = 1; // 申诉
  static const AiAppealType repainting = 2; // 重绘中
  static const AiAppealType repaintOk = 3; // 重绘完成
  static const AiAppealType reapintFail = 4; // 重绘失败
  static const AiAppealType reject = 5; // 驳回
  static const AiAppealType kf = 6; // 转人工处理
  static const AiAppealType kfDone = 7; // 人工完成

  static String name(AiAppealType? type) => switch (type) {
        none => '申诉', // 这里状态是未申诉，显示为申诉
        appeal => '申诉中',
        repainting => '重绘中',
        repaintOk => '重绘完成',
        reapintFail => '重绘失败',
        reject => '驳回',
        kf => '人工处理',
        kfDone => '人工完成',
        _ => ''
      };
}

// 服务器有4种状态, 前端只有3种状态
enum AiRecordClientStatus { none, making, success, error }

// AI 记录状态
typedef AiRecordStatus = String;

abstract class AiRecordStatusEnum {
  static const AiRecordStatus none = '';
  static const AiRecordStatus send = 'send'; // 发送中
  static const AiRecordStatus received = 'received'; // 处理中
  static const AiRecordStatus success = 'success'; // 成功
  static const AiRecordStatus error = 'error'; // 失败

  static AiRecordClientStatus to(AiRecordStatus status) {
    return switch (status) {
      send || received => AiRecordClientStatus.making,
      success => AiRecordClientStatus.success,
      error => AiRecordClientStatus.error,
      _ => AiRecordClientStatus.none,
    };
  }
}

// AI消耗类型
enum AiCostType { fail, num, gold }

// 视频榜单类型
typedef ShiPinRankType = int;

class ShiPinRankTypeEnum {
  static const ShiPinRankType day = 1; // 每日精选
  static const ShiPinRankType week = 2; // 每周精选
  static const ShiPinRankType month = 3; // 每月精选
  static const ShiPinRankType total = 4; // 总榜精选
}
