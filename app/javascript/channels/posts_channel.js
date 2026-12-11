import consumer from "channels/consumer"

consumer.subscriptions.create({channel: "PostsChannel", gamejam_id: document.querySelector('.posts').getAttribute('data-gamejam-id')', jam_command_id: document.querySelector('.info').getAttribute('data-jam-command-id')}, {
  received(data) {
    this.appendLineAbove(data)

  appendLineAbove(data) {
    const html = this.createLine(data)
    const element = document.querySelector('.posts')
    element.insertAdjacentHTML("afterbegin", html)
  },

  createLine(data) {
    return `
    <div class="info_block" style="break-inside: avoid"> 
      <small>Written <%= ${data["created_at"]} %></small>
      <h3 class="yellow_headline"><%= link_to ${data["title"]}, gamejam_jam_command_post_path(${data["gamejam_id"]}, ${data["jam_command_id"]}, ${data["post_id"]}) %></h3> 
      <div> by <%= link_to ${data["jam_command_name"]}, gamejam_jam_command_path(${data["gamejam_id"]}, ${data["jam_command_id"]}}) %> </div>
      <div><%= ${data["summary"]} %></div>
    </div>
    `
  }
  }
});
