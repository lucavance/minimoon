///|
/// Standalone native Page reference for the five public replay scenarios.
pub fn native_reference_page() -> String {
  (
    #|const title = "draft_editor/draft-title", note = "draft_editor/draft-note"
    #|const buttons = new Set(["draft_editor/save-draft","draft_editor/notes","draft_editor/page-send","work/send","dynamic/arm-focused-reorder"])
    #|Page({
    #|  data: {title:"",note:"",status:"",notes:false,rows:["k:focus-probe","k:a","k:b","k:c"]},
    #|  onLoad() { this.revision = 0; this.alive = true },
    #|  onUnload() { this.alive = false; this.local?.abort(); clearTimeout(this.reorder) },
    #|  replayControl(key) {
    #|    if (key === title || key === note || key === "dynamic/name") {
    #|      const field = key === note ? "note" : "title"
    #|      return {field, scalar:true, node:{identity:key,props:{value:this.data[field]}}}
    #|    }
    #|    if (buttons.has(key)) return {field:key,node:{identity:key}}
    #|  },
    #|  replayKeys() { return this.data.rows },
    #|  __mmDispatchInput(event) {
    #|    const key = event.currentTarget.dataset.minimoonInput
    #|    this.revision++
    #|    this.setData({[key === note ? "note" : "title"]:event.detail.value})
    #|  },
    #|  __mmDispatchTap(event) {
    #|    switch (event.currentTarget.dataset.minimoonTap) {
    #|      case "draft_editor/notes": this.setData({notes:!this.data.notes}); break
    #|      case "draft_editor/save-draft":
    #|        wx.setStorage({key:"draft",data:{title:this.data.title,note:this.data.note},
    #|          success:() => this.setData({status:"当前内容已保存到本地"}),
    #|          fail:() => this.setData({status:"本地写入失败"})})
    #|        break
    #|      case "dynamic/arm-focused-reorder":
    #|        this.reorder = setTimeout(() => this.setData({rows:[this.data.rows[0],this.data.rows[3],this.data.rows[1],this.data.rows[2]]}),10000)
    #|        break
    #|      case "draft_editor/page-send":
    #|      case "work/send": {
    #|        const revision = this.revision
    #|        const task = wx.request({method:"POST",url:"https://echo.apifox.com/post",data:{title:this.data.title,note:this.data.note},
    #|          success:() => { if (this.alive) this.setData({status:revision === this.revision ? "回显成功" : "内容已修改，请发送当前内容。"}) },
    #|          fail:() => { if (this.alive) this.setData({status:"发送失败"}) }})
    #|        if (event.currentTarget.dataset.minimoonTap === "draft_editor/page-send") this.local = task
    #|        break
    #|      }
    #|    }
    #|  }
    #|})
  )
}
