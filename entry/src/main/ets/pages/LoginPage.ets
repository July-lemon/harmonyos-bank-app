import { AlertDialog,promptAction, router } from '@kit.ArkUI'
import axios, { AxiosError, AxiosResponse } from '@ohos/axios'
import { UsersModel } from '../model/LoginModel'

@Entry
@Component
struct LoginPage {
  @State message: string = 'Hello World';
  @State selectedIndex: number = 0
  //用户名输入框的获取数据
  @State private inputName: string = ''
  //密码输入框的获取数据
  @State private inputPassword: string = ''
  @State private users: UsersModel[] = [];
  //获取后端用户数据，进行登录验证
  async loginCommit() {
    //使用axios读取用户列表 http://xxxx:8080/springboot/userslist'
    await axios.get<UsersModel,AxiosResponse<UsersModel[]>,null>('http://192.168.139.61:8080/springboot/usersList')
      .then((response: AxiosResponse<UsersModel[]>) => {
        // 获取到的数据赋值给users数组
        this.users=response.data;
        console.info('获取到的数据:'+JSON.stringify(this.users));
      })
      .catch((error: AxiosError) => {
        console.info('捕获到异常:',JSON.stringify(error));
        promptAction.showToast({
          message: '未连接到网络',
          duration: 3000,
        })
      })
      .then(()=> {
        // 总是会执行
      });
    //登录验证
    for (let i=0;i<this.users.length;i++){
      if (this.users[i].name==this.inputName&&this.users[i].password==this.inputPassword){
        promptAction.showToast({
          message: '登陆成功',
          duration: 3000,
        })
        router.pushUrl({
          url:"pages/BankPage"
        })
      }else {
        console.log("登录失败")
      }

    }
  }

  @Builder
  myBuilder(itemIndex:number,title:string,img:ResourceStr,selImg:ResourceStr){
    Column(){
      Image(itemIndex == this.selectedIndex ? selImg :img)
        .width(30)
      Text(title)
        .foregroundColor(itemIndex == this.selectedIndex ? "#9a8e82" :Color.Black)
    }

  }

  build() {
    Column(){
      Column(){
        //账号输入框，水平布局
        Row(){
          Text('账号：')
            .fontSize(16)
          TextInput({text: this.inputName , placeholder: '输入用户名'})
            // 设置placeholder提示语颜色
            .placeholderColor(Color.Grey)
              // 设置placeholder提示语大小，字体粗细
            .placeholderFont({ size: 14, weight: 400 })
              //设置宽度和高度
            .width('80%')
            .height(40)
              //设置组件的外边距，padding为设置组建的内边距
            .margin(20)
              //设置字体大小和颜色
            .fontSize(14)
            .fontColor(Color.Black)
              //光标颜色
            .caretColor('#1AB095')
              // 输入过滤器正则表达式
            .inputFilter('[a-z]', (e) => {
              console.log(JSON.stringify(e))
            })
            .onChange((value: string) => {
              this.inputName = value
            })
        }
        .width('90%')

        // 密码输入框
        Row() {
          Text('密码：')
            .fontSize(16)
          TextInput({ placeholder: '输入密码',text: this.inputPassword })
            .caretColor('#1AB095')
            .width('80%')
            .height(40)
            .margin(20)
            .type(InputType.Password)
            .maxLength(9)
            .showPasswordIcon(true)
              //将输入框内容赋值给inputPassword
            .onChange((value: string) => {
              this.inputPassword = value
            })
        }
        .width('90%')

        Blank()
        //登录按钮
        Button('登录')
          .width(150)
          .height(50)
          .margin(10)
          .backgroundColor('#007dfe')
          .onClick(() => {
            this.loginCommit()
          })
      }.width('100%')
    }
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .width('100%')



  }
}