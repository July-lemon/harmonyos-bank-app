import { promptAction, router } from '@kit.ArkUI';
import axios, { AxiosError, AxiosResponse } from '@ohos/axios';
import { GoodssModel } from '../model/GoodsModel';

const API_BASE_URL = "http://192.168.139.61:8080/springboot";  // 将接口路径配置为常量

// 文本超出时的统一样式处理
@Extend(Text)
function ellipsisTextOverFlow(line: number = 2) {
  .textOverflow({ overflow: TextOverflow.Ellipsis })
  .maxLines(line)
}

interface GeneratedObjectLiteralInterface_1 {
  page: number;
  pageSize: number;
  title: string;
}

@Entry
@Component
struct Index {
  @State private goodss: GoodssModel[] = [];  // 存储商品列表
  @State private isLoading: boolean = false;      // 是否正在加载
  @State private inputName: string = "";           // 输入框内容
  @State private hasQueried: boolean = false;      // 是否已查询
  @State private page: number = 1;                 // 当前页数
  @State private pageSize: number = 5;             // 每页显示的条数（改为 5）
  @State private hasMoreData: boolean = true;      // 是否还有更多数据

  // 获取后端文章数据
  async getGoodss() {
    this.isLoading = true; // 设置加载状态
    try {
      // 拼接分页和模糊查询条件
      const params: GeneratedObjectLiteralInterface_1 = {
        page: this.page,
        pageSize: this.pageSize,
        title: this.inputName  // 使用输入框内容进行模糊查询
      };

      // 使用常量 API_BASE_URL 来配置请求 URL
      const response: AxiosResponse<GoodssModel[]> = await axios.get(`${API_BASE_URL}/searchGoodssByTitle`, { params });

      // 打印返回的数据，确保格式正确
      console.info('获取到的商品数据:', JSON.stringify(response.data));

      if (response.data.length < this.pageSize) {
        this.hasMoreData = false;  // 没有更多数据
      } else {
        this.hasMoreData = true;  // 还有更多数据
      }

      // 将获取到的文章数据赋值给 articles
      if (this.page === 1) {
        this.goodss = response.data;  // 如果是第一页，直接替换数据
      } else {
        this.goodss = response.data;  // 每次只显示当前页的数据
      }
    } catch (error) {
      if (error.response) {
        console.error('响应错误:', error.response.data);
        promptAction.showToast({ message: '服务器错误，请稍后再试', duration: 3000 });
      } else if (error.request) {
        console.error('请求错误:', error.request);
        promptAction.showToast({ message: '请求失败，请检查网络连接', duration: 3000 });
      } else {
        console.error('错误信息:', error.message);
        promptAction.showToast({ message: '网络错误，未能加载数据', duration: 3000 });
      }
    } finally {
      this.isLoading = false;  // 无论请求成功与否，结束加载状态
    }
  }

  // 下一页处理
  private nextPage() {
    if (this.hasMoreData) {
      this.page++;  // 增加页数
      this.getGoodss();  // 请求下一页数据
    }
  }

  // 返回上一页处理
  private prevPage() {
    if (this.page > 1) {
      this.page--;  // 减少页数
      this.getGoodss();  // 请求上一页数据
    }
  }

  // 触发查询功能
  private searchGoodss() {
    this.page = 1;  // 每次查询时，重置为第一页
    this.getGoodss();  // 根据输入内容进行查询
    this.hasQueried = true;  // 标记为已查询
  }

  build() {
    Scroll() {
      if (this.isLoading) {
        Text('正在加载商品，请稍候...')
          .fontSize(16)
          .margin({ top: 20 });
      } else {
        Column() {
          // 返回按钮放在左上角
          Row() {
            Button('返回')
              .width(80)
              .height(40)
              .backgroundColor('#FD5F6D')
              .fontColor(Color.White)
              .onClick(() => router.back())
              .margin({ top: 20, left: -170 })  // 设置左上角位置
              .borderRadius(5);  // 给按钮添加圆角
          }

          Text('热销商品')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 10 })
            .fontColor('#333');

          // 输入框和查询按钮的布局
          Row() {
            TextInput({ text: this.inputName, placeholder: '请输入商品名称搜索' })
              .type(InputType.Normal)
              .backgroundColor("#f1f1f1")
              .placeholderColor("#999")
              .placeholderFont({ size: 14, weight: 400 })
              .width('60%')
              .height(40)
              .margin({ top: 20, left: 20, right: 10 })
              .fontSize(14)
              .fontColor(Color.Black)
              .caretColor('#1AB095')
              .inputFilter('[\\u4e00-\\u9fa5\\w\\s.,?!:;()-]+')
              .onChange(value => this.inputName = value);

            // 查询按钮
            Button('查询')
              .width(80)
              .height(40)
              .backgroundColor('#FD5F6D')
              .margin({ top: 20 })
              .fontColor(Color.White)
              .onClick(() => this.searchGoodss()); // 点击查询时执行查询
          }
          .margin({
            bottom:20
          })

          // 根据查询状态决定按钮的显示
          if (this.hasQueried) {
            Column() {
              ForEach(this.goodss, (goods: GoodssModel, index) => {
                Row() {
                  Column({ space: 5 }) {
                    Text(goods.title)
                      .width("100%")
                      .fontSize(15)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333')
                      .ellipsisTextOverFlow(2);
                    Row(){
                      Text(goods.leixing)
                        .fontSize(13)
                        .fontColor("#5c0381a7")
                        .margin({
                          right:5
                        })
                        .padding(5)
                        .backgroundColor("#5c9adaf3")
                        .borderRadius(5)
                      Text(goods.distance)
                        .fontSize(13)
                        .fontColor("#5c4a4947")
                        .margin({ left: 0 });
                      Text(goods.price)
                        .fontSize(13)
                        .fontColor("#5c3c3c3c")
                        .margin({
                          right:5
                        })

                    }
                    .width("100%")

                  }
                  .width("67%")

                  Image($r(`${goods.images}`))
                    .width("30%")
                    .margin({
                      right: 5,
                      left:5
                    })
                    .borderRadius(10)
                }
                .height(130)
                .backgroundColor("#fff1f6ef")
                .borderStyle(BorderStyle.Solid)
                .borderWidth(3)
                .borderColor("#a9dedbd5")
                .margin({ bottom: 10 });
              });

              // 上一页和下一页按钮
              Row() {
                Button('上一页')
                  .width(150)
                  .height(50)
                  .margin(20)
                  .backgroundColor('#1AB095')
                  .fontColor(Color.White)
                  .onClick(() => this.prevPage());

                // 下一页按钮只有在有更多数据时显示
                if (this.hasMoreData) {
                  Button('下一页')
                    .width(150)
                    .height(50)
                    .margin(20)
                    .backgroundColor('#1AB095')
                    .fontColor(Color.White)
                    .onClick(() => this.nextPage());
                }
              }
            }
          }
        }
        .backgroundColor("#f4f4f4")
        .width("100%");
      }
    }
    .width("100%")
    .height("100%");
  }
}
