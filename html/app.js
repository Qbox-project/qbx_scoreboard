window.addEventListener("message", (event) => {
  switch (event.data.action) {
    case "open":
      Open(event.data);
      break;
    case "close":
      Close();
      break;
  }
});

const Open = (data) => {
  Setup(data);
  $(".scoreboard-block").fadeIn(150);
};

const Close = () => {
  $(".scoreboard-block").fadeOut(150);
};

const GetStatusIcon = (activity, services) => {
  if (activity.busy) return "fa-clock";

  const requiredServices = { leo: activity.minimumPolice || 0, ...activity.requiredServices };
  const isAvailable = Object.entries(requiredServices).every(
    ([service, amount]) => (services[service] || 0) >= amount
  );
  return isAvailable ? "fa-check" : "fa-times";
};

const Setup = (data) => {
  const activities = Object.values(data.activities).sort((a, b) => String(a.label).localeCompare(b.label));
  let scoreboardHtml = "";
  activities.forEach((activity) => {
    scoreboardHtml += `
      <div class="scoreboard-info-beam">
        <div class="info-beam-title">
            <p>${activity.label}</p>
        </div>
        <div class="info-beam-status"><i class="fas ${GetStatusIcon(activity, data.services)}"></i></div>
      </div>
    `;
  });
  scoreboardHtml += `
    <div class="scoreboard-info-beam" style="background: rgba(241, 229, 66, 0.651)">
      <div class="info-beam-title-players">
        <p>Total Players</p>
      </div>
      <div class="info-beam-status" id="total-players" style="color: #ededed">
        <p>${data.players} of ${data.maxPlayers}</p>
      </div>
    </div>
  `;
  $(".scoreboard-info").html(scoreboardHtml);
};
