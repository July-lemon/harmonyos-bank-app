@Builder
function navItem(icon:ResourceStr,name:string) {
  //有参数进行封装
  Column({ space: 10 }) {
    Image(icon)
      .width(28)
      .margin({
        bottom: 3
      })
    Text(name)
      .fontSize(12)
      .fontColor("#666")

  }
  .layoutWeight(1)
}

@Entry
@Component
struct AllPage {
  @State message: string = 'Hello World';

  build() {
    Column(){
      Scroll(){
        Column(){
          // 第一行精选
          Column(){
            Text("精选")
              .margin({left:-300,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.shengqiangxinyongka"),"信用卡")
              navItem($r("app.media.jijin"),"基金")
              navItem($r("app.media.zhanghuzl"),"账户总览")
              navItem($r("app.media.licai"),"理财")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              navItem($r("app.media.duobaolicai"),"多宝理财")
              navItem($r("app.media.huoqianguanjia"),"活钱管家")
              navItem($r("app.media.xinfuzhuanqu"),"薪服专区")
              navItem($r("app.media.wangdian"),"网点")
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          // 第二行第三方服务
          Column(){
            Text("第三方服务")
              .margin({left:-240,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.xuetang"),"定投学堂")
              navItem($r("app.media.suzhou"),"苏州不动产查询")
              navItem($r("app.media.ranqi"),"燃气在线缴费")
              navItem($r("app.media.Gengduoo"),"更多")
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          // 第三行查询
          Column(){
            Text("查询")
              .margin({left:-300,bottom:10})
              .fontSize(20)
            Row(){
              Column(){
                Image($r("app.media.zhanghuzl"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("账户总览")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({left:-90,right:30})
              Column(){
                Image($r("app.media.shourumingxi"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("收支明细")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({right:30})
              Column(){
                Image($r("app.media.jiaoyichaxun"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("交易查询")
                  .fontSize(12)
                  .fontColor("#666")
              }
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          // 第四行财富
          Column(){
            Text("财富")
              .margin({left:-300,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.huoqianguanjia"),"朝朝宝")
              navItem($r("app.media.zhaozhaoying2"),"朝朝盈2号")
              navItem($r("app.media.zhaozhaoying"),"朝朝盈")
              navItem($r("app.media.licai"),"理财")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              navItem($r("app.media.jijin"),"基金")
              navItem($r("app.media.sixiangtouzi"),"私享投资")
              navItem($r("app.media.cunkuan1"),"存款")
              navItem($r("app.media.baoxian"),"保险")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              navItem($r("app.media.huangjin"),"黄金")
              navItem($r("app.media.yinzhengqizhuanzhang"),"银证期转账")
              navItem($r("app.media.kuaishu"),"快赎专区")
              navItem($r("app.media.chicangshouyi"),"持仓收益")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              navItem($r("app.media.shenghuo"),"债券")
              navItem($r("app.media.tree"),"TREE配置")
              navItem($r("app.media.yanglao"),"养老金融")
              navItem($r("app.media.jinxiaokui"),"金小葵管家")
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          // 第五行转账
          Column(){
            Text("转账")
              .margin({left:-300,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.zhuanzhang"),"转账")
              navItem($r("app.media.tahangzhuanru"),"他行转入")
              navItem($r("app.media.tahangkachaxun"),"他行卡查询")
              navItem($r("app.media.zijinguiji"),"资金归集")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              Column(){
                Image($r("app.media.xinyongkahuankuan"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("信用卡还款")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({left:-150,right:20})
              Column(){
                Image($r("app.media.mianduimian"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("面对面红包")
                  .fontSize(12)
                  .fontColor("#666")
              }
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          //   第六行 贷款
          Column(){
            Text("贷款")
              .margin({left:-300,bottom:10})
              .fontSize(20)
            Row(){
              Column(){
                Image($r("app.media.jieqian"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("借钱")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({left:-140,right:50})
              Column(){
                Image($r("app.media.wodedaikuan"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("我的贷款")
                  .fontSize(12)
                  .fontColor("#666")
              }
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          // 第七行跨境金融
          Column(){
            Text("跨境汇款")
              .margin({left:-250,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.kuajing"),"跨境金融")
              navItem($r("app.media.waijinggouhui"),"外汇购汇")
              navItem($r("app.media.waijingjiehui"),"外汇结汇")
              navItem($r("app.media.jingwaihuikuan"),"境外汇款")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              Column(){
                Image($r("app.media.kuajinglicaitong"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("跨境理财通")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({left:-155,right:20})

            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          // 第八行信用卡
          Column(){
            Text("信用卡")
              .margin({left:-270,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.xinyongkahuankuan"),"信用卡")
              navItem($r("app.media.shenqingxinyongka"),"申请信用卡")
              navItem($r("app.media.fenqihuankuan"),"分期还款")
              navItem($r("app.media.wangshangzhifu"),"网上支付")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              Column(){
                Image($r("app.media.zengzhibaozhang"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("增值保障")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({left:-145,right:20})

            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          //第九行便民
          Column(){
            Text("便民")
              .margin({left:-300,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.bianmin"),"便民服务")
              navItem($r("app.media.xinyongbaogao"),"个人信用报告")
              navItem($r("app.media.liushuidayin"),"流水打印")
              navItem($r("app.media.cunkuanzhengming"),"存款证明")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              Column(){
                Image($r("app.media.kaijufapiao"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("开具发票")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({left:-150,right:30})
              Column(){
                Image($r("app.media.saomacunqukuan"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("扫码存取款")
                  .fontSize(12)
                  .fontColor("#666")
              }
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
          // 第十行生活
          Column(){
            Text("财富")
              .margin({left:-300,bottom:10})
              .fontSize(20)
            Row(){
              navItem($r("app.media.remen"),"热门活动")
              navItem($r("app.media.yinzhengqizhuanzhang"),"充值中心")
              navItem($r("app.media.shenghuojiaofei"),"生活缴费")
              navItem($r("app.media.xianshitehui"),"限时特惠")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              navItem($r("app.media.dianyingpiao"),"影票")
              navItem($r("app.media.fanpiao"),"饭票")
              navItem($r("app.media.zhangshangshangcheng"),"掌上商城")
              navItem($r("app.media.jiaotongchuxing"),"交通出行")
            }
            .margin({left:12,right:12,bottom:8})
            Row(){
              Column(){
                Image($r("app.media.fukuanma"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("付款码")
                  .fontSize(12)
                  .fontColor("#666")
              }
              .margin({left:-140,right:45})
              Column(){
                Image($r("app.media.shoukuanma"))
                  .width(28)
                  .margin({
                    bottom: 8
                  })
                Text("收款码")
                  .fontSize(12)
                  .fontColor("#666")
              }
            }
            .margin({left:12,right:12})
          }
          .margin({bottom:30})
        }
      }

    }
    // .backgroundColor("#FEDED2")
    .height('100%')
    .width('100%')
  }
}